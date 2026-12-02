"""Abonnement SunShare : même formule pour consommateurs et producteurs, premier mois offert.

L'abonnement donne le droit de rejoindre une boucle et de voir son tableau de bord. Son état local
ne change que par les webhooks Stripe (jamais sur la foi du retour du navigateur après paiement) ;
à chaque événement, l'abonnement est relu chez Stripe, ce qui rend l'ordre d'arrivée sans effet.
"""

import logging
from datetime import date, datetime

from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.orm import Session

from app.models import StripeEvent, Subscription, SubscriptionStatus
from app.payments import PaymentGateway, RemoteSubscription
from app.timesteps import PARIS

logger = logging.getLogger(__name__)

# Statuts qui ouvrent les fonctions réservées aux abonnés. Les impayés (past_due) gardent l'accès
# pendant les relances de Stripe, en attendant une règle dédiée.
ACCESS_STATUSES = {SubscriptionStatus.trialing, SubscriptionStatus.active, SubscriptionStatus.past_due}
# Abonnement en cours ou en voie de l'être : pas de seconde souscription
ONGOING_STATUSES = ACCESS_STATUSES | {
    SubscriptionStatus.incomplete,
    SubscriptionStatus.unpaid,
    SubscriptionStatus.paused,
}


def has_access(subscription: Subscription | None) -> bool:
    return subscription is not None and subscription.status in ACCESS_STATUSES


def trial_available(subscription: Subscription | None) -> bool:
    return subscription is None or not subscription.trial_used


def trial_end_from(now: datetime) -> datetime:
    """Fin du mois offert : même heure, même jour le mois suivant (heure de Paris), ou le dernier
    jour de ce mois s'il est plus court (31 janvier → 28 ou 29 février)."""
    local = now.astimezone(PARIS)
    year, month = (local.year + 1, 1) if local.month == 12 else (local.year, local.month + 1)
    next_first = date(year + 1, 1, 1) if month == 12 else date(year, month + 1, 1)
    last_day = (next_first - date(year, month, 1)).days
    return local.replace(year=year, month=month, day=min(local.day, last_day))


def apply(subscription: Subscription, remote: RemoteSubscription) -> None:
    subscription.stripe_subscription_id = remote.id
    try:
        subscription.status = SubscriptionStatus(remote.status)
    except ValueError:
        logger.warning("Statut Stripe inconnu %r pour %s", remote.status, remote.id)
    subscription.plan = remote.plan
    subscription.trial_end = remote.trial_end
    subscription.current_period_end = remote.current_period_end
    subscription.cancel_at_period_end = remote.cancel_at_period_end
    if remote.trial_end is not None:
        subscription.trial_used = True


def _for_customer(db: Session, customer_id: str) -> Subscription | None:
    return db.scalar(
        select(Subscription).where(Subscription.stripe_customer_id == customer_id).with_for_update()
    )


def handle_event(db: Session, gateway: PaymentGateway, event: dict) -> None:
    """Applique un événement Stripe vérifié ; un événement déjà traité est ignoré."""
    first_time = db.scalar(
        pg_insert(StripeEvent)
        .values(id=event["id"], type=event["type"])
        .on_conflict_do_nothing(index_elements=[StripeEvent.id])
        .returning(StripeEvent.id)
    )
    if first_time is None:
        return

    kind, obj = event["type"], event["data"]["object"]
    if kind == "checkout.session.completed" and obj.get("mode") == "subscription":
        subscription_id = obj["subscription"]
    elif kind.startswith("customer.subscription."):
        subscription_id = obj["id"]
    else:
        db.commit()
        return

    subscription = _for_customer(db, obj["customer"])
    if subscription is None:
        logger.warning("Événement %s : client Stripe %s inconnu", event["id"], obj["customer"])
    elif subscription.stripe_subscription_id in (None, subscription_id) or (
        subscription.status not in ONGOING_STATUSES
    ):
        apply(subscription, gateway.subscription(subscription_id))
    else:
        # Événement d'un ancien abonnement alors qu'un autre est en cours : ignoré
        logger.info("Événement %s : abonnement %s remplacé", event["id"], subscription_id)
    db.commit()
