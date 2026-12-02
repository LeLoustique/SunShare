"""Abonnement : formules, souscription (Checkout), webhooks Stripe signés, accès réservé aux abonnés."""

import uuid
from datetime import UTC, datetime, timedelta
from types import SimpleNamespace

import pytest
import stripe

from app.config import settings
from app.db import SessionLocal
from app.main import app
from app.models import Subscription, SubscriptionPlan, SubscriptionStatus
from app.payments import (
    PaymentsUnavailable,
    RemoteSubscription,
    StripeGateway,
    _prices_cache,
    get_payment_gateway,
)
from app.subscriptions import trial_end_from
from app.timesteps import PARIS
from tests.helpers import FAKE_PAYMENTS, admin_headers, client, send_webhook, user_headers

NOW = datetime.now(UTC)


def subscription_of(headers):
    return client.get("/api/v1/me/subscription", headers=headers).json()


def customer_of(headers) -> str:
    user_id = client.get("/api/v1/me", headers=headers).json()["id"]
    with SessionLocal() as db:
        return db.get(Subscription, uuid.UUID(user_id)).stripe_customer_id


def checkout(headers, plan="monthly"):
    return client.post(
        "/api/v1/me/subscription/checkout", json={"plan": plan}, headers=headers
    )


def stripe_state(customer, status="trialing", trial=True, plan=SubscriptionPlan.monthly,
                 cancel=False) -> str:
    """Abonnement tel que Stripe le renverra ; renvoie son identifiant."""
    subscription_id = f"sub_{uuid.uuid4().hex[:14]}"
    FAKE_PAYMENTS.subscriptions[subscription_id] = RemoteSubscription(
        id=subscription_id,
        customer_id=customer,
        status=status,
        plan=plan,
        trial_end=NOW + timedelta(days=30) if trial else None,
        current_period_end=NOW + timedelta(days=30),
        cancel_at_period_end=cancel,
    )
    return subscription_id


def update_stripe(subscription_id, **changes):
    remote = FAKE_PAYMENTS.subscriptions[subscription_id]
    FAKE_PAYMENTS.subscriptions[subscription_id] = RemoteSubscription(**vars(remote) | changes)


def subscribe(headers, **state) -> str:
    """Parcours complet : Checkout, paiement chez Stripe, webhook de fin de Checkout."""
    assert checkout(headers).status_code == 200
    customer = customer_of(headers)
    subscription_id = stripe_state(customer, **state)
    response = send_webhook("checkout.session.completed", {
        "id": "cs_test", "mode": "subscription", "customer": customer,
        "subscription": subscription_id,
    })
    assert response.status_code == 200, response.text
    return subscription_id


@pytest.fixture
def newcomer():
    """Compte sans abonnement."""
    return user_headers(subscribed=False)


# --- Mois offert ---------------------------------------------------------------------------------


@pytest.mark.parametrize(("start", "end"), [
    (datetime(2026, 12, 15, 10, 30), datetime(2027, 1, 15, 10, 30)),
    (datetime(2027, 1, 31, 9, 0), datetime(2027, 2, 28, 9, 0)),
    (datetime(2028, 1, 31, 9, 0), datetime(2028, 2, 29, 9, 0)),  # année bissextile
    (datetime(2027, 3, 15, 12, 0), datetime(2027, 4, 15, 12, 0)),  # passage à l'heure d'été
])
def test_un_mois_offert_au_calendrier(start, end):
    assert trial_end_from(start.replace(tzinfo=PARIS)) == end.replace(tzinfo=PARIS)


# --- Formules et état ----------------------------------------------------------------------------


def test_formules_aux_prix_de_stripe(newcomer):
    response = client.get("/api/v1/subscription/plans", headers=newcomer)
    assert response.status_code == 200
    assert response.json() == [
        {"plan": "monthly", "amount_eur": "5.00"},
        {"plan": "yearly", "amount_eur": "50.00"},
    ]
    assert client.get("/api/v1/subscription/plans").status_code == 401


def test_nouveau_compte_sans_abonnement(newcomer):
    assert subscription_of(newcomer) == {
        "status": "none", "plan": None, "trial_end": None, "current_period_end": None,
        "cancel_at_period_end": False, "has_access": False, "trial_available": True,
    }


# --- Accès réservé aux abonnés -------------------------------------------------------------------


def test_tableau_de_bord_et_adhesion_reserves_aux_abonnes(newcomer):
    assert client.get("/api/v1/me/dashboard", headers=newcomer).status_code == 402
    assert client.get("/api/v1/me/curves", headers=newcomer).status_code == 402
    response = client.post(
        f"/api/v1/loops/{uuid.uuid4()}/join", json={"meter_id": str(uuid.uuid4())},
        headers=newcomer,
    )
    assert response.status_code == 402
    assert "abonnement" in response.json()["detail"]
    # Le reste reste ouvert : boucles proposées, profil, factures émises
    assert client.get("/api/v1/loops/available", headers=newcomer).status_code == 200
    assert client.get("/api/v1/me/statements", headers=newcomer).status_code == 200


def test_l_administrateur_n_a_pas_besoin_d_abonnement():
    assert client.get("/api/v1/me/dashboard", headers=admin_headers()).status_code == 200


# --- Souscription --------------------------------------------------------------------------------


def test_checkout_avec_le_mois_offert(newcomer):
    response = checkout(newcomer, "yearly")

    assert response.status_code == 200
    customer = customer_of(newcomer)
    assert response.json()["url"] == f"https://checkout.stripe.test/{customer}"
    session = FAKE_PAYMENTS.checkouts[-1]
    assert session["plan"] is SubscriptionPlan.yearly
    assert timedelta(days=27) < session["trial_end"] - NOW < timedelta(days=32)
    assert session["success_url"] == f"{settings.app_url}/#/profil?abonnement=ok"
    # Rien n'est acquis tant que Stripe n'a pas confirmé par webhook
    assert subscription_of(newcomer)["has_access"] is False


def test_un_checkout_abandonne_puis_repris_garde_le_meme_client(newcomer):
    checkout(newcomer)
    first = customer_of(newcomer)
    checkout(newcomer)
    assert customer_of(newcomer) == first
    assert FAKE_PAYMENTS.checkouts[-1]["trial_end"] is not None


def test_parcours_complet_d_un_abonne(newcomer):
    subscribe(newcomer)

    state = subscription_of(newcomer)
    assert (state["status"], state["plan"], state["has_access"]) == ("trialing", "monthly", True)
    assert state["trial_available"] is False
    assert client.get("/api/v1/me/dashboard", headers=newcomer).status_code == 200
    # Déjà abonné : on passe par le portail, pas par un second Checkout
    assert checkout(newcomer).status_code == 409
    portal = client.post("/api/v1/me/subscription/portal", headers=newcomer)
    assert portal.json()["url"].startswith("https://billing.stripe.test/")


def test_resiliation_puis_reabonnement_sans_second_mois_offert(newcomer):
    subscription_id = subscribe(newcomer)
    customer = customer_of(newcomer)

    # Résiliation programmée dans le portail : accès conservé jusqu'à l'échéance
    update_stripe(subscription_id, status="active", cancel_at_period_end=True)
    send_webhook("customer.subscription.updated", {"id": subscription_id, "customer": customer})
    state = subscription_of(newcomer)
    assert (state["status"], state["cancel_at_period_end"], state["has_access"]) == (
        "active", True, True,
    )

    update_stripe(subscription_id, status="canceled")
    send_webhook("customer.subscription.deleted", {"id": subscription_id, "customer": customer})
    assert subscription_of(newcomer)["has_access"] is False
    assert client.get("/api/v1/me/dashboard", headers=newcomer).status_code == 402

    assert checkout(newcomer).status_code == 200
    assert FAKE_PAYMENTS.checkouts[-1]["trial_end"] is None


def test_un_impaye_garde_l_acces_pour_l_instant(newcomer):
    subscription_id = subscribe(newcomer, status="active", trial=False)
    update_stripe(subscription_id, status="past_due")
    send_webhook(
        "customer.subscription.updated", {"id": subscription_id, "customer": customer_of(newcomer)}
    )
    assert subscription_of(newcomer)["status"] == "past_due"
    assert subscription_of(newcomer)["has_access"] is True


def test_portail_sans_abonnement(newcomer):
    assert client.post("/api/v1/me/subscription/portal", headers=newcomer).status_code == 404


# --- Webhooks ------------------------------------------------------------------------------------


def test_un_evenement_rejoue_est_ignore(newcomer):
    checkout(newcomer)
    customer = customer_of(newcomer)
    subscription_id = stripe_state(customer)
    event = ("customer.subscription.created", {"id": subscription_id, "customer": customer})

    send_webhook(*event, event_id="evt_rejoue")
    update_stripe(subscription_id, status="canceled")
    assert send_webhook(*event, event_id="evt_rejoue").status_code == 200

    assert subscription_of(newcomer)["status"] == "trialing"


def test_l_ordre_d_arrivee_est_sans_effet(newcomer):
    """L'état est relu chez Stripe : un vieil événement « created » arrivé en dernier ne fait pas
    revenir à l'essai."""
    subscription_id = subscribe(newcomer)
    update_stripe(subscription_id, status="active")
    customer = customer_of(newcomer)
    send_webhook("customer.subscription.created", {"id": subscription_id, "customer": customer})
    assert subscription_of(newcomer)["status"] == "active"


def test_les_evenements_d_un_ancien_abonnement_sont_ignores(newcomer):
    old = subscribe(newcomer, status="canceled")
    current = subscribe(newcomer, trial=False, status="active")
    update_stripe(old, status="incomplete_expired")

    send_webhook("customer.subscription.updated", {"id": old, "customer": customer_of(newcomer)})

    with SessionLocal() as db:
        row = db.query(Subscription).filter_by(stripe_subscription_id=current).one()
        assert row.status is SubscriptionStatus.active


def test_signature_invalide_ou_absente_refusee(newcomer):
    obj = {"id": "sub_x", "customer": "cus_x"}
    assert send_webhook("customer.subscription.updated", obj, secret="whsec_pirate").status_code == 400
    response = client.post("/api/v1/webhooks/stripe", content=b"{}")
    assert response.status_code == 400


def test_client_inconnu_et_evenement_non_suivi_acceptes_sans_effet():
    obj = {"id": "sub_inconnu", "customer": "cus_inconnu"}
    assert send_webhook("customer.subscription.updated", obj).status_code == 200
    assert send_webhook("invoice.paid", {"id": "in_x", "customer": "cus_inconnu"}).status_code == 200


def test_stripe_indisponible(newcomer):
    checkout(newcomer)
    customer = customer_of(newcomer)
    subscription_id = stripe_state(customer)
    event = ("customer.subscription.created", {"id": subscription_id, "customer": customer})

    FAKE_PAYMENTS.available = False
    assert client.get("/api/v1/subscription/plans", headers=newcomer).status_code == 502
    assert checkout(newcomer).status_code == 502
    # Le webhook échoue : Stripe le renverra, et il sera alors traité
    assert send_webhook(*event, event_id="evt_panne").status_code == 502

    FAKE_PAYMENTS.available = True
    assert send_webhook(*event, event_id="evt_panne").status_code == 200
    assert subscription_of(newcomer)["status"] == "trialing"


def test_paiement_non_configure(newcomer, monkeypatch):
    monkeypatch.setitem(app.dependency_overrides, get_payment_gateway, get_payment_gateway)
    monkeypatch.setattr(settings, "stripe_secret_key", "")
    assert client.get("/api/v1/subscription/plans", headers=newcomer).status_code == 503
    monkeypatch.setattr(settings, "stripe_webhook_secret", "")
    assert send_webhook("invoice.paid", {"customer": "cus_x"}).status_code == 503


# --- Client Stripe (traduction des objets Stripe, sans réseau) -----------------------------------


def stripe_gateway(**v1) -> StripeGateway:
    gateway = StripeGateway("sk_test_inutilise")
    gateway._client = SimpleNamespace(v1=SimpleNamespace(**v1))
    return gateway


def test_stripe_traduit_un_abonnement():
    remote = {
        "id": "sub_1", "customer": "cus_1", "status": "trialing", "trial_end": 1798761600,
        "cancel_at_period_end": False,
        "items": {"data": [{"current_period_end": 1798761600,
                            "price": {"lookup_key": "sunshare_yearly"}}]},
    }
    gateway = stripe_gateway(subscriptions=SimpleNamespace(retrieve=lambda _id: remote))

    subscription = gateway.subscription("sub_1")
    assert subscription.plan is SubscriptionPlan.yearly
    assert subscription.trial_end == datetime(2027, 1, 1, tzinfo=UTC)
    assert subscription.current_period_end == datetime(2027, 1, 1, tzinfo=UTC)


def test_stripe_prix_en_euros_exacts(monkeypatch):
    monkeypatch.setitem(_prices_cache, "loaded_at", float("-inf"))
    prices = {"data": [
        {"id": "price_m", "lookup_key": "sunshare_monthly", "unit_amount": 500},
        {"id": "price_y", "lookup_key": "sunshare_yearly", "unit_amount": 5000},
    ]}
    gateway = stripe_gateway(prices=SimpleNamespace(list=lambda _params: prices))
    assert [str(p.amount_eur) for p in gateway.plans()] == ["5.00", "50.00"]


def test_stripe_erreur_et_prix_manquant(monkeypatch):
    monkeypatch.setitem(_prices_cache, "loaded_at", float("-inf"))

    def down(*_args):
        raise stripe.APIConnectionError("réseau coupé")

    with pytest.raises(PaymentsUnavailable):
        stripe_gateway(customers=SimpleNamespace(create=down)).create_customer(
            uuid.uuid4(), "a@b.fr", "A B"
        )
    empty = stripe_gateway(prices=SimpleNamespace(list=lambda _params: {"data": []}))
    with pytest.raises(PaymentsUnavailable, match="stripe_setup"):
        empty.plans()
