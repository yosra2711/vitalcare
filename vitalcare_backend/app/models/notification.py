#  VitalCare — Modèle Notification

from sqlalchemy import (
    Column, Integer, String, Boolean,
    DateTime, ForeignKey, Text, Enum as SQLEnum
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import Base
import enum


class TypeNotifEnum(str, enum.Enum):
    NOUVEAU_DOSSIER  = "nouveau"
    VALIDE           = "valide"
    CONSULTATION     = "consultation"
    RAPPORT_MODIFIE  = "modifie"
    RAPPEL           = "rappel"
    URGENT           = "urgent"


class Notification(Base):
    __tablename__ = "notifications"

    id              = Column(Integer, primary_key=True, index=True)
    destinataire_id = Column(
        Integer, ForeignKey("users.id"), nullable=False
    )
    expediteur_id   = Column(
        Integer, ForeignKey("users.id"), nullable=True
    )

    # Contenu 
    titre   = Column(String(255), nullable=False)
    message = Column(Text, nullable=False)
    type    = Column(SQLEnum(TypeNotifEnum), nullable=False)

    # Référence dossier 
    patient_id    = Column(
        Integer, ForeignKey("patients.id"), nullable=True
    )
    numero_dossier = Column(String(50), nullable=True)

    # Statut 
    lu         = Column(Boolean, default=False)
    date_envoi = Column(DateTime, server_default=func.now())
    date_lu    = Column(DateTime, nullable=True)

    # Relations 
    destinataire = relationship(
        "User",
        back_populates="notifications",
        foreign_keys=[destinataire_id],
    )