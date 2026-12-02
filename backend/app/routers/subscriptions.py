from datetime import datetime
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Request, status
from fastapi.concurrency import run_in_threadpool

from app import subscriptions
from app.config import settings
from app.deps import CurrentUser, DbSession
from app.models import Subscription
from app.payments import PaymentGateway, PaymentsUnavailable, get_payment_gateway, verify_webhook
from app.schemas import CheckoutRequest, PlanOut, RedirectOut, SubscriptionOut
from app.timesteps import PARIS

router = APIRouter(tags=["abonnement"])

Gateway = Annotated[PaymentGateway, Depends(get_payment_gateway)]
PAYMENTS_DOWN = HTTPException(
    status.HTTP_502_BAD_GATEWAY, "Service de paiement momentanément indisponible"
)
# Retour dans l'app web (routes go_router en mode « hash »)
PROFILE_URL = "/#/profil"


@router.get("/subscription/plans", response_model=list[PlanOut])
def list_subscription_plans(_user: CurrentUser, gateway: Gateway) -> list[PlanOut]:
    """Formules proposées (mensuelle, annuelle), aux prix TTC fixés dans Stripe."""
    try:
        return [PlanOut(plan=p.plan, amount_eur=p.amount_eur) for p in gateway.plans()]
    except PaymentsUnavailable:
        raise PAYMENTS_DOWN from None


@router.get("/me/subscription", response_model=SubscriptionOut)
def read_my_subscription(user: CurrentUser, db: DbSession) -> SubscriptionOut:
    subscription = db.get(Subscription, user.id)
    return SubscriptionOut(
        status=subscription.status if subscription else "none",
        plan=subscription.plan if subscription else None,
        trial_end=subscription.trial_end if subscription else None,
        current_period_end=subscription.current_period_end if subscription else None,
        cancel_at_period_end=subscription.cancel_at_period_end if subscription else False,
        has_access=subscriptions.has_access(subscription),
        trial_available=subscriptions.trial_available(subscription),
    )


@router.post("/me/subscription/checkout", response_model=RedirectOut)
def start_subscription_checkout(
    data: CheckoutRequest, user: CurrentUser, db: DbSession, gateway: Gateway
) -> RedirectOut:
    """Page de paiement Stripe pour souscrire ; le premier mois est offert s'il n'a jamais servi."""
    subscription = db.get(Subscription, user.id, with_for_update=True)
    if subscription is not None and subscription.status in subscriptions.ONGOING_STATUSES:
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            "Vous avez déjà un abonnement : gérez-le depuis le portail client",
        )
    try:
        if subscription is None:
            customer_id = gateway.create_customer(
                user.id, user.email, f"{user.first_name} {user.last_name}"
            )
            subscription = Subscription(user_id=user.id, stripe_customer_id=customer_id)
            db.add(subscription)
            db.commit()
        trial_end = (
            subscriptions.trial_end_from(datetime.now(PARIS))
            if subscriptions.trial_available(subscription)
            else None
        )
        url = gateway.checkout_url(
            subscription.stripe_customer_id,
            user.id,
            data.plan,
            trial_end,
            success_url=f"{settings.app_url}{PROFILE_URL}?abonnement=ok",
            cancel_url=f"{settings.app_url}{PROFILE_URL}?abonnement=annule",
        )
    except PaymentsUnavailable:
        raise PAYMENTS_DOWN from None
    return RedirectOut(url=url)


@router.post("/me/subscription/portal", response_model=RedirectOut)
def open_subscription_portal(user: CurrentUser, db: DbSession, gateway: Gateway) -> RedirectOut:
    """Portail client Stripe : moyen de paiement, factures, changement de formule, résiliation."""
    subscription = db.get(Subscription, user.id)
    if subscription is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Aucun abonnement")
    try:
        url = gateway.portal_url(
            subscription.stripe_customer_id, return_url=f"{settings.app_url}{PROFILE_URL}"
        )
    except PaymentsUnavailable:
        raise PAYMENTS_DOWN from None
    return RedirectOut(url=url)


@router.post("/webhooks/stripe", include_in_schema=False)
async def stripe_webhook(request: Request, db: DbSession, gateway: Gateway) -> dict:
    """Événements Stripe signés : seule source de vérité sur l'état des abonnements."""
    try:
        event = verify_webhook(await request.body(), request.headers.get("stripe-signature"))
    except ValueError:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "Signature Stripe invalide") from None
    try:
        await run_in_threadpool(subscriptions.handle_event, db, gateway, event)
    except PaymentsUnavailable:
        # Stripe renverra l'événement plus tard
        db.rollback()
        raise PAYMENTS_DOWN from None
    return {"received": True}
