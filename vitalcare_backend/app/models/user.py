#  VitalCare — Modèle User (SQLAlchemy)
#  Table : users
#  Contient : Médecins Spécialistes, Anesthésistes, Admins

from sqlalchemy import (
    Column, Integer, String, Boolean,
    DateTime, Enum as SQLEnum, Text
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import Base
import enum


# Rôles possibles 
class RoleEnum(str, enum.Enum):
    SPECIALISTE  = "SPECIALISTE"
    ANESTHESISTE = "ANESTHESISTE"
    ADMIN        = "ADMIN"


# Statuts du compte 
class StatutEnum(str, enum.Enum):
    EN_ATTENTE = "EN_ATTENTE"
    ACTIF      = "ACTIF"
    SUSPENDU   = "SUSPENDU"
    REJETE     = "REJETE"


class User(Base):
    __tablename__ = "users"

    # Identifiants 
    id       = Column(Integer, primary_key=True, index=True)
    nom      = Column(String(100), nullable=False)
    prenom   = Column(String(100), nullable=False)
    email    = Column(String(255), unique=True, index=True, nullable=False)
    tel      = Column(String(20), nullable=True)

    # Sécurité 
    password_hash = Column(String(255), nullable=False)

    # Rôle et spécialité 
    role        = Column(SQLEnum(RoleEnum), nullable=False)
    specialite  = Column(String(150), nullable=True)

    # Justificatif professionnel (chemin fichier) 
    justificatif_path = Column(String(500), nullable=True)
    numero_ordinal    = Column(String(100), nullable=True)

    # Statut du compte 
    statut = Column(
        SQLEnum(StatutEnum),
        default=StatutEnum.EN_ATTENTE,
        nullable=False,
    )

    # Blocage login (sécurité) 
    tentatives_echouees = Column(Integer, default=0, nullable=False)
    bloque_jusqu_a      = Column(DateTime, nullable=True)

    # Timestamps 
    date_creation       = Column(DateTime, server_default=func.now())
    derniere_connexion  = Column(DateTime, nullable=True)
    derniere_modif      = Column(
        DateTime,
        server_default=func.now(),
        onupdate=func.now(),
    )

    # Relations
    # Un médecin spécialiste crée des dossiers patients
    dossiers_crees = relationship(
        "Patient",
        back_populates="specialiste",
        foreign_keys="Patient.specialiste_id",
    )
    # Un anesthésiste prend des décisions
    decisions = relationship(
        "Decision",
        back_populates="anesthesiste",
    )
    # Notifications reçues
    notifications = relationship(
        "Notification",
        back_populates="destinataire",
        foreign_keys="Notification.destinataire_id",
    )

    def __repr__(self):
        return (
            f"<User {self.prenom} {self.nom} "
            f"| {self.role} | {self.statut}>"
        )