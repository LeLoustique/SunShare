from typing import Annotated

import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.orm import Session

from app.db import get_db
from app.models import Subscription, User, UserRole
from app.security import decode_token
from app.subscriptions import has_access

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/v1/auth/login")

DbSession = Annotated[Session, Depends(get_db)]


def unauthorized(detail: str = "Jeton invalide ou expiré") -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail=detail,
        headers={"WWW-Authenticate": "Bearer"},
    )


def get_current_user(token: Annotated[str, Depends(oauth2_scheme)], db: DbSession) -> User:
    try:
        user_id = decode_token(token, "access")
    except (jwt.InvalidTokenError, ValueError, KeyError):
        raise unauthorized() from None
    user = db.get(User, user_id)
    if user is None:
        raise unauthorized()
    return user


CurrentUser = Annotated[User, Depends(get_current_user)]


def get_admin_user(user: CurrentUser) -> User:
    if user.role is not UserRole.admin:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Réservé à l'administrateur de la PMO")
    return user


AdminUser = Annotated[User, Depends(get_admin_user)]


def get_subscribed_user(user: CurrentUser, db: DbSession) -> User:
    """Rejoindre une boucle et voir son tableau de bord sont réservés aux abonnés (l'administrateur
    de la PMO n'a pas d'abonnement)."""
    if user.role is not UserRole.admin and not has_access(db.get(Subscription, user.id)):
        raise HTTPException(
            status.HTTP_402_PAYMENT_REQUIRED,
            "Un abonnement SunShare est nécessaire pour accéder à cette fonctionnalité",
        )
    return user


SubscribedUser = Annotated[User, Depends(get_subscribed_user)]
