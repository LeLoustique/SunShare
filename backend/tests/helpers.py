"""Outils partagés par les tests de l'API (base réelle, géocodage simulé)."""

import hashlib
import hmac
import json
import math
import time
import uuid
from decimal import Decimal

from fastapi.testclient import TestClient
from sqlalchemy import select

from app.db import SessionLocal
from app.geocoding import Address, GeocodingUnavailable
from app.main import app
from app.models import Subscription, SubscriptionPlan, SubscriptionStatus, User, UserRole
from app.payments import PaymentsUnavailable, PlanPrice

client = TestClient(app)
PASSWORD = "MotDePasseSolide42"

AMIENS = Address(
    label="8 Boulevard du Port 80000 Amiens",
    postcode="80000",
    city="Amiens",
    longitude=2.290084,
    latitude=49.897442,
    score=0.97,
)


def site(km_east: float) -> Address:
    """Adresse fictive à `km_east` km à l'est (négatif : à l'ouest) de AMIENS, sur le même parallèle."""
    km_per_degree = 111.32 * math.cos(math.radians(AMIENS.latitude))
    return Address(
        label=f"Site à {km_east:+.2f} km 80000 Amiens",
        postcode="80000",
        city="Amiens",
        longitude=AMIENS.longitude + km_east / km_per_degree,
        latitude=AMIENS.latitude,
        score=0.97,
    )


class FakeGeocoder:
    """Connaît AMIENS et les adresses fabriquées par `site()` ; `available=False` simule une panne."""

    available = True

    def _check(self):
        if not FakeGeocoder.available:
            raise GeocodingUnavailable

    def suggest(self, query):
        self._check()
        return [AMIENS] if "port" in query.lower() else []

    def locate(self, label):
        self._check()
        if label == AMIENS.label:
            return AMIENS
        if label.startswith("Site à "):
            return site(float(label.split()[2]))
        return None


def new_prm() -> str:
    return str(uuid.uuid4().int)[:14]


def register(role: str = "mixed", subscribed: bool = True) -> str:
    """Nouveau compte ; abonné par défaut (rejoindre une boucle et le tableau de bord l'exigent)."""
    email = f"test-{uuid.uuid4().hex[:12]}@sunshare-test.fr"
    user = client.post("/api/v1/auth/register", json={
        "email": email,
        "password": PASSWORD,
        "first_name": "Test",
        "last_name": "Utilisateur",
        "role": role,
    }).json()
    if subscribed:
        with SessionLocal() as db:
            db.add(Subscription(
                user_id=user["id"],
                stripe_customer_id=f"cus_test_{uuid.uuid4().hex[:14]}",
                status=SubscriptionStatus.active,
                plan=SubscriptionPlan.monthly,
            ))
            db.commit()
    return email


def headers_for(email: str) -> dict[str, str]:
    tokens = client.post(
        "/api/v1/auth/login", data={"username": email, "password": PASSWORD}
    ).json()
    return {"Authorization": f"Bearer {tokens['access_token']}"}


def user_headers(role: str = "mixed", subscribed: bool = True) -> dict[str, str]:
    return headers_for(register(role, subscribed))


def admin_headers() -> dict[str, str]:
    """Le rôle admin ne se choisit pas à l'inscription : on le donne directement en base."""
    email = register("consumer")
    with SessionLocal() as db:
        db.scalar(select(User).where(User.email == email)).role = UserRole.admin
        db.commit()
    return headers_for(email)


def loop_with_members(admin, members, joined_at="2026-10-01", **loop_fields):
    """Crée une boucle et y fait entrer un nouvel utilisateur par membre (sens, km à l'est).

    Les adhésions sont validées à `joined_at` (None : laissées en attente). Renvoie l'id de la
    boucle et, pour chaque membre, ses en-têtes d'authentification et l'id de son compteur.
    """
    data = {"name": "Boucle simulée", "price_eur_kwh": "0.18"}
    loop = client.post("/api/v1/admin/loops", json=data | loop_fields, headers=admin).json()
    joined = []
    for direction, km in members:
        headers = user_headers("mixed")
        meter = {"prm": new_prm(), "direction": direction, "address": site(km).label}
        if direction == "production":
            meter["peak_kw"] = 9
        meter_id = client.post("/api/v1/meters", json=meter, headers=headers).json()["id"]
        member = client.post(
            f"/api/v1/loops/{loop['id']}/join", json={"meter_id": meter_id}, headers=headers
        ).json()
        if joined_at:
            client.post(
                f"/api/v1/admin/loops/{loop['id']}/members/{member['id']}/approve",
                json={"joined_at": joined_at},
                headers=admin,
            )
        joined.append((headers, uuid.UUID(meter_id)))
    return uuid.UUID(loop["id"]), joined


class FakePaymentGateway:
    """Stripe simulé : `subscriptions` = abonnements tels que Stripe les renverrait ;
    `available=False` simule une panne."""

    def __init__(self):
        self.available = True
        self.subscriptions = {}
        self.checkouts = []

    def _check(self):
        if not self.available:
            raise PaymentsUnavailable("panne simulée")

    def plans(self):
        self._check()
        return [
            PlanPrice(plan=SubscriptionPlan.monthly, amount_eur=Decimal("5.00")),
            PlanPrice(plan=SubscriptionPlan.yearly, amount_eur=Decimal("50.00")),
        ]

    def create_customer(self, user_id, email, name):
        self._check()
        return f"cus_{uuid.uuid4().hex[:14]}"

    def checkout_url(self, customer_id, user_id, plan, trial_end, success_url, cancel_url):
        self._check()
        self.checkouts.append({
            "customer_id": customer_id, "plan": plan, "trial_end": trial_end,
            "success_url": success_url, "cancel_url": cancel_url,
        })
        return f"https://checkout.stripe.test/{customer_id}"

    def portal_url(self, customer_id, return_url):
        self._check()
        return f"https://billing.stripe.test/{customer_id}"

    def subscription(self, subscription_id):
        self._check()
        return self.subscriptions[subscription_id]


FAKE_PAYMENTS = FakePaymentGateway()
WEBHOOK_SECRET = "whsec_test_sunshare"


def send_webhook(event_type: str, obj: dict, event_id: str | None = None, secret=WEBHOOK_SECRET):
    """Envoie un événement Stripe signé comme le fait Stripe (en-tête Stripe-Signature)."""
    payload = json.dumps({
        "id": event_id or f"evt_{uuid.uuid4().hex}",
        "object": "event",
        "type": event_type,
        "data": {"object": obj},
    })
    timestamp = int(time.time())
    signature = hmac.new(
        secret.encode(), f"{timestamp}.{payload}".encode(), hashlib.sha256
    ).hexdigest()
    return client.post(
        "/api/v1/webhooks/stripe",
        content=payload,
        headers={"stripe-signature": f"t={timestamp},v1={signature}",
                 "content-type": "application/json"},
    )
