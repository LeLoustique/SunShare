"""Crée dans Stripe le produit « Abonnement SunShare » et ses deux prix TTC (rejouable sans doublon).

Les prix sont repérés par leur `lookup_key` (app/payments.py) : l'application ne contient aucun
montant. Un prix Stripe ne se modifie pas ; pour changer un tarif, en créer un nouveau avec
`--remplacer` (la clé passe au nouveau prix, les abonnés existants gardent l'ancien).

Usage, depuis backend/ avec le venv activé :
    python scripts/stripe_setup.py                       # 5 €/mois et 50 €/an
    python scripts/stripe_setup.py --mensuel 6 --remplacer
"""

import argparse
import sys
from decimal import Decimal
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import stripe

from app.config import settings
from app.models import SubscriptionPlan
from app.payments import PLAN_LOOKUP_KEYS

PRODUCT_ID = "sunshare_subscription"
INTERVALS = {SubscriptionPlan.monthly: "month", SubscriptionPlan.yearly: "year"}

parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
parser.add_argument("--mensuel", type=Decimal, default=Decimal(5), help="€ TTC par mois")
parser.add_argument("--annuel", type=Decimal, default=Decimal(50), help="€ TTC par an")
parser.add_argument("--remplacer", action="store_true", help="remplace un prix existant")
args = parser.parse_args()

if not settings.stripe_secret_key:
    sys.exit("STRIPE_SECRET_KEY manquant dans backend/.env")
client = stripe.StripeClient(settings.stripe_secret_key)
mode = "TEST" if settings.stripe_secret_key.startswith("sk_test_") else "PRODUCTION"
print(f"Compte Stripe en mode {mode}")

try:
    client.v1.products.retrieve(PRODUCT_ID)
except stripe.InvalidRequestError:
    client.v1.products.create({
        "id": PRODUCT_ID,
        "name": "Abonnement SunShare",
        "description": "Mise en relation et suivi de l'autoconsommation collective",
    })
    print(f"Produit {PRODUCT_ID} créé")

amounts = {SubscriptionPlan.monthly: args.mensuel, SubscriptionPlan.yearly: args.annuel}
for plan, amount in amounts.items():
    key = PLAN_LOOKUP_KEYS[plan]
    existing = client.v1.prices.list({"lookup_keys": [key], "active": True})["data"]
    if existing and not args.remplacer:
        current = Decimal(existing[0]["unit_amount"]).scaleb(-2)
        print(f"{key} : déjà présent ({current} €), inchangé")
        continue
    price = client.v1.prices.create({
        "product": PRODUCT_ID,
        "currency": "eur",
        # Centimes, sans flottant
        "unit_amount": int(amount * 100),
        "recurring": {"interval": INTERVALS[plan]},
        # Prix affiché TTC (particuliers)
        "tax_behavior": "inclusive",
        "lookup_key": key,
        "transfer_lookup_key": True,
    })
    print(f"{key} : {amount} € créé ({price['id']})")
