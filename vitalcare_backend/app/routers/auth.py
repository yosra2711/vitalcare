#  VitalCare — Router Auth
#  Endpoints : /api/auth/*

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.security import (
    get_current_user, decode_token,
    create_access_token,
)
from app.schemas.auth import (
    RegisterRequest, LoginRequest,
    TokenResponse, UserResponse,
    UpdateProfileRequest, RefreshRequest,
)
from app.services.auth_service import AuthService

router = APIRouter(prefix="/api/auth", tags=["Authentification"])


# POST /api/auth/register 
@router.post(
    "/register",
    status_code=status.HTTP_201_CREATED,
    summary="Inscription médecin",
)
def register(
    data: RegisterRequest,
    db:   Session = Depends(get_db),
):
    """
    Crée un compte médecin en statut EN_ATTENTE.
    L'administrateur devra valider la demande.
    """
    user = AuthService.register(db, data)
    return {
        "message": (
            "Inscription enregistrée. "
            "En attente de validation par l'administrateur."
        ),
        "user_id": user.id,
        "email":   user.email,
    }


# POST /api/auth/login
@router.post(
    "/login",
    response_model=TokenResponse,
    summary="Connexion",
)
def login(
    data: LoginRequest,
    db:   Session = Depends(get_db),
):
    return AuthService.login(db, data)


# POST /api/auth/refresh 
@router.post(
    "/refresh",
    summary="Rafraîchir le token",
)
def refresh_token(
    data: RefreshRequest,
    db:   Session = Depends(get_db),
):
    """Génère un nouvel access_token depuis le refresh_token."""
    from app.models.user import User

    payload = decode_token(data.refresh_token)

    if payload.get("type") != "refresh":
        from fastapi import HTTPException
        raise HTTPException(
            status_code=401,
            detail="Token de rafraîchissement invalide",
        )

    user = db.query(User).filter(
        User.id == payload.get("sub")
    ).first()

    if not user:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Utilisateur introuvable")

    new_token = create_access_token({
        "sub":   user.id,
        "email": user.email,
        "role":  user.role,
    })

    return {"access_token": new_token, "token_type": "bearer"}


# GET /api/auth/me 
@router.get(
    "/me",
    response_model=UserResponse,
    summary="Mon profil",
)
def get_me(current_user=Depends(get_current_user)):
    """Retourne le profil de l'utilisateur connecté."""
    return current_user


# PUT /api/auth/me 
@router.put(
    "/me",
    response_model=UserResponse,
    summary="Mettre à jour mon profil",
)
def update_me(
    data:         UpdateProfileRequest,
    db:           Session = Depends(get_db),
    current_user  = Depends(get_current_user),
):
    """Met à jour nom, prénom, téléphone ou mot de passe."""
    return AuthService.update_profile(db, current_user, data)


# POST /api/auth/logout 
@router.post("/logout", summary="Déconnexion")
def logout(current_user=Depends(get_current_user)):
    """
    Déconnexion côté client — invalide le token localement.
    (Le token JWT expire naturellement côté serveur)
    """
    return {"message": "Déconnexion réussie"}