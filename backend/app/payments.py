"""Prestataire de paiement des abonnements : Stripe Billing, derrière une interface métier.

Le reste de l'application ne parle qu'à `PaymentGateway` : les tests la remplacent par un faux, sans
aucun appel réseau. Les prix vivent dans Stripe (repérés par leur `lookup_key`, créés par
`scripts/stripe_setup.py`) : le code ne contient aucun montant. Aucune donnée bancaire ne transite
par l'API : la carte se saisit sur les pages Stripe (Checkout, portail client).
"""

import time
import uuid
from dataclasses import dataclass
from datetime import UTC, datetime
from decimal import Decimal
from typing import Protocol

import stripe
from fastapi import HTTPException, status

from app.config import settings
from app.models import SubscriptionPlan

# Prix Stripe de chaque formule
PLAN_LOOKUP_KEYS = {
    SubscriptionPlan.monthly: "sunshare_monthly",
    SubscriptionPlan.yearly: "sunshare_yearly",
}
PLAN_BY_LOOKUP_KEY = {key: plan for plan, key in PLAN_LOOKUP_KEYS.items()}


class PaymentsUnavailable(Exception):
    """Stripe injoignable ou en erreur."""


@dataclass(frozen=True)
class PlanPrice:
    plan: SubscriptionPlan
    amount_eur: Decimal


@dataclass(frozen=True)
class RemoteSubscription:
    """État d'un abonnement tel que Stripe le connaît."""

    id: str
    customer_id: str
    status: str
    plan: SubscriptionPlan | None
    trial_end: datetime | None
    current_period_end: datetime | None
    cancel_at_period_end: bool


class PaymentGateway(Protocol):
    def plans(self) -> list[PlanPrice]: ...

    def create_customer(self, user_id: uuid.UUID, email: str, name: str) -> str:
        """Crée le client Stripe ; renvoie son identifiant (cus_…)."""
        ...

    def checkout_url(
        self,
        customer_id: str,
        user_id: uuid.UUID,
        plan: SubscriptionPlan,
        trial_end: datetime | None,
        success_url: str,
        cancel_url: str,
    ) -> str: ...

    def portal_url(self, customer_id: str, return_url: str) -> str: ...

    def subscription(self, subscription_id: str) -> RemoteSubscription: ...


def _datetime(timestamp: int | None) -> datetime | None:
    return None if timestamp is None else datetime.fromtimestamp(timestamp, UTC)


# Les prix changent rarement : relus chez Stripe au plus une fois par heure, partagés par les requêtes
PRICES_TTL_SECONDS = 3600
_prices_cache: dict[str, object] = {"loaded_at": float("-inf"), "prices": {}}


class StripeGateway:
    def __init__(self, api_key: str):
        self._client = stripe.StripeClient(api_key)

    def _call(self, request, *args):
        try:
            return request(*args)
        except stripe.StripeError as error:
            raise PaymentsUnavailable(str(error)) from error

    def _price(self, plan: SubscriptionPlan) -> stripe.Price:
        if time.monotonic() - _prices_cache["loaded_at"] > PRICES_TTL_SECONDS:
            found = self._call(
                self._client.v1.prices.list,
                {"lookup_keys": list(PLAN_LOOKUP_KEYS.values()), "active": True},
            )
            _prices_cache["prices"] = {PLAN_BY_LOOKUP_KEY[p["lookup_key"]]: p for p in found["data"]}
            _prices_cache["loaded_at"] = time.monotonic()
        try:
            return _prices_cache["prices"][plan]
        except KeyError:
            raise PaymentsUnavailable(
                f"Prix « {PLAN_LOOKUP_KEYS[plan]} » absent de Stripe : lancer scripts/stripe_setup.py"
            ) from None

    def plans(self) -> list[PlanPrice]:
        return [
            # Centimes → euros, exact (500 → « 5.00 »)
            PlanPrice(plan=plan, amount_eur=Decimal(self._price(plan)["unit_amount"]).scaleb(-2))
            for plan in SubscriptionPlan
        ]

    def create_customer(self, user_id: uuid.UUID, email: str, name: str) -> str:
        customer = self._call(self._client.v1.customers.create, {
            "email": email,
            "name": name,
            "preferred_locales": ["fr"],
            "metadata": {"user_id": str(user_id)},
        })
        return customer["id"]

    def checkout_url(self, customer_id, user_id, plan, trial_end, success_url, cancel_url) -> str:
        subscription_data = {"metadata": {"user_id": str(user_id)}}
        if trial_end is not None:
            subscription_data["trial_end"] = int(trial_end.timestamp())
        session = self._call(self._client.v1.checkout.sessions.create, {
            "mode": "subscription",
            "customer": customer_id,
            "client_reference_id": str(user_id),
            "line_items": [{"price": self._price(plan)["id"], "quantity": 1}],
            "subscription_data": subscription_data,
            "locale": "fr",
            "success_url": success_url,
            "cancel_url": cancel_url,
        })
        return session["url"]

    def portal_url(self, customer_id: str, return_url: str) -> str:
        session = self._call(
            self._client.v1.billing_portal.sessions.create,
            {"customer": customer_id, "return_url": return_url},
        )
        return session["url"]

    def subscription(self, subscription_id: str) -> RemoteSubscription:
        remote = self._call(self._client.v1.subscriptions.retrieve, subscription_id)
        # Depuis l'API « basil » (2025), la période courante est portée par chaque ligne
        item = remote["items"]["data"][0]
        return RemoteSubscription(
            id=remote["id"],
            customer_id=remote["customer"],
            status=remote["status"],
            plan=PLAN_BY_LOOKUP_KEY.get(item["price"]["lookup_key"]),
            trial_end=_datetime(remote["trial_end"]),
            current_period_end=_datetime(item["current_period_end"]),
            cancel_at_period_end=remote["cancel_at_period_end"],
        )


def get_payment_gateway() -> PaymentGateway:
    if not settings.stripe_secret_key:
        raise HTTPException(
            status.HTTP_503_SERVICE_UNAVAILABLE, "Paiement des abonnements non configuré"
        )
    return StripeGateway(settings.stripe_secret_key)


def verify_webhook(payload: bytes, signature: str | None) -> dict:
    """Vérifie la signature Stripe du webhook ; lève ValueError si elle est absente ou fausse.

    Renvoie l'événement en dictionnaire simple (un StripeObject n'accepte pas `.get`)."""
    if not settings.stripe_webhook_secret:
        raise HTTPException(status.HTTP_503_SERVICE_UNAVAILABLE, "Webhooks Stripe non configurés")
    try:
        event = stripe.Webhook.construct_event(payload, signature, settings.stripe_webhook_secret)
    except stripe.SignatureVerificationError as error:
        raise ValueError(str(error)) from error
    return event.to_dict()
