from datetime import datetime, timedelta
from sqlalchemy.orm import Session
from fastapi import HTTPException, status
from app.models.user import User, StatutEnum
from app.schemas.auth import RegisterRequest, LoginRequest
from app.core.security import (
    hash_password, verify_password,
    create_access_token, create_refresh_token,
)
from app.core.config import settings


class AuthService:

    @staticmethod
    def register(db: Session, data: RegisterRequest) -> User:
        existing = db.query(User).filter(
            User.email == data.email
        ).first()

        if existing:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Un compte existe déjà avec cet email",
            )

        user = User(
            nom            = data.nom,
            prenom         = data.prenom,
            email          = data.email,
            tel            = data.tel,
            password_hash  = hash_password(data.password),
            role           = data.role,
            specialite     = data.specialite,
            numero_ordinal = data.numero_ordinal,
            statut         = StatutEnum.EN_ATTENTE,
        )

        db.add(user)
        db.commit()
        db.refresh(user)
        return user

    @staticmethod
    def login(db: Session, data: LoginRequest) -> dict:
        # 1. Trouve l'utilisateur
        user = db.query(User).filter(
            User.email == data.email
        ).first()

        if not user:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Email ou mot de passe incorrect",
            )

        # 2. Compte bloqué ?
        if user.bloque_jusqu_a:
            if datetime.utcnow() < user.bloque_jusqu_a:
                restant = user.bloque_jusqu_a - datetime.utcnow()
                minutes = int(restant.total_seconds() // 60) + 1
                raise HTTPException(
                    status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                    detail=f"Compte bloqué. Réessayez dans {minutes} minute(s).",
                )
            else:
                user.bloque_jusqu_a      = None
                user.tentatives_echouees = 0
                db.commit()

        # 3. Statut du compte
        if user.statut == StatutEnum.EN_ATTENTE:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Compte en attente de validation par l'administrateur",
            )

        if user.statut == StatutEnum.SUSPENDU:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Compte suspendu. Contactez l'administrateur.",
            )

        if user.statut == StatutEnum.REJETE:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Demande d'inscription rejetée.",
            )

        # 4. Mot de passe correct ?
        if not verify_password(data.password, user.password_hash):
            user.tentatives_echouees += 1

            if user.tentatives_echouees >= settings.MAX_TENTATIVES_LOGIN:
                user.bloque_jusqu_a = datetime.utcnow() + timedelta(
                    minutes=settings.BLOCAGE_DUREE_MINUTES
                )
                db.commit()
                raise HTTPException(
                    status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                    detail=(
                        f"Compte bloqué après {settings.MAX_TENTATIVES_LOGIN} tentatives. "
                        f"Réessayez dans {settings.BLOCAGE_DUREE_MINUTES} minutes."
                    ),
                )

            db.commit()
            restantes = settings.MAX_TENTATIVES_LOGIN - user.tentatives_echouees
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail=f"Mot de passe incorrect. {restantes} tentative(s) restante(s).",
            )

        # 5. Connexion réussie
        user.tentatives_echouees = 0
        user.bloque_jusqu_a      = None
        user.derniere_connexion  = datetime.utcnow()
        db.commit()

        token_data = {
            "sub":   user.id,
            "email": user.email,
            "role":  user.role,
        }

        return {
            "access_token":  create_access_token(token_data),
            "refresh_token": create_refresh_token(token_data),
            "token_type":    "bearer",
            "expires_in":    settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
            "user": {
                "id":        user.id,
                "nom":       user.nom,
                "prenom":    user.prenom,
                "email":     user.email,
                "role":      user.role,
                "specialite": user.specialite,
            },
        }

    @staticmethod
    def update_profile(db: Session, user: User, data) -> User:
        if data.nom:
            user.nom = data.nom
        if data.prenom:
            user.prenom = data.prenom
        if data.tel:
            user.tel = data.tel
        if data.password:
            user.password_hash = hash_password(data.password)

        db.commit()
        db.refresh(user)
        return user