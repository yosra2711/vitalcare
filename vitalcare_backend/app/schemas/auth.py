#  VitalCare — Schémas Pydantic : Auth
#  Validation entrée/sortie des endpoints auth

from pydantic import BaseModel, EmailStr, validator
from typing import Optional
from datetime import datetime
from app.models.user import RoleEnum


# Register 
class RegisterRequest(BaseModel):
    nom:       str
    prenom:    str
    email:     EmailStr
    tel:       Optional[str] = None
    password:  str
    role:      RoleEnum
    specialite: Optional[str] = None
    numero_ordinal: Optional[str] = None

    @validator("password")
    def password_strength(cls, v):
        if len(v) < 8:
            raise ValueError("Minimum 8 caractères")
        if not any(c.isupper() for c in v):
            raise ValueError("Au moins 1 majuscule requise")
        if not any(c.isdigit() for c in v):
            raise ValueError("Au moins 1 chiffre requis")
        return v

    @validator("nom", "prenom")
    def no_empty(cls, v):
        if not v.strip():
            raise ValueError("Ne peut pas être vide")
        return v.strip()


# Login 
class LoginRequest(BaseModel):
    email:    EmailStr
    password: str


# Réponses 
class TokenResponse(BaseModel):
    access_token:  str
    refresh_token: str
    token_type:    str = "bearer"
    expires_in:    int  # secondes
    user:          dict  

class RefreshRequest(BaseModel):
    refresh_token: str


# Profil utilisateur 
class UserResponse(BaseModel):
    id:                  int
    nom:                 str
    prenom:              str
    email:               str
    tel:                 Optional[str]
    role:                str
    specialite:          Optional[str]
    statut:              str
    date_creation:       datetime
    derniere_connexion:  Optional[datetime]

    class Config:
        from_attributes = True


# Mise à jour profil 
class UpdateProfileRequest(BaseModel):
    nom:       Optional[str] = None
    prenom:    Optional[str] = None
    tel:       Optional[str] = None
    password:  Optional[str] = None

    @validator("password")
    def password_strength(cls, v):
        if v and len(v) < 8:
            raise ValueError("Minimum 8 caractères")
        return v


# Reset password 
class ResetPasswordRequest(BaseModel):
    email: EmailStr