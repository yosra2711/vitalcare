#  VitalCare — Modèle Patient (SQLAlchemy)
#  Table : patients

from sqlalchemy import (
    Column, Integer, String, Float, Boolean,
    DateTime, ForeignKey, Text, Enum as SQLEnum
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import Base
import enum


class UrgenceEnum(str, enum.Enum):
    ELECTIVE  = "elective"
    URGENCE   = "urgence"


class StatutDossierEnum(str, enum.Enum):
    NOUVEAU      = "nouveau"
    EN_ANALYSE   = "en_analyse"
    VALIDE       = "valide"
    CONSULTATION = "consultation"


class Patient(Base):
    __tablename__ = "patients"

    id = Column(Integer, primary_key=True, index=True)

    # Identité 
    nom           = Column(String(100), nullable=False)
    prenom        = Column(String(100), nullable=False)
    numero_dossier = Column(String(50), unique=True, index=True)
    age           = Column(Integer, nullable=True)
    poids         = Column(Float, nullable=True)
    taille        = Column(Float, nullable=True)

    # Biologie 
    groupe_sanguin = Column(String(5), nullable=True)
    rhesus         = Column(String(5), nullable=True)
    allergies      = Column(Text, nullable=True)

    # Chirurgie 
    diagnostic       = Column(String(255), nullable=False)
    type_acte        = Column(String(255), nullable=True)
    urgence          = Column(
        SQLEnum(UrgenceEnum),
        default=UrgenceEnum.ELECTIVE,
    )
    reserve_sanguine = Column(Boolean, default=False)

    # Antécédents 
    antecedents_medicaux     = Column(Text, nullable=True)
    antecedents_chirurgicaux = Column(Text, nullable=True)
    medications              = Column(Text, nullable=True)  # JSON string

    # Évaluation clinique 
    prothese_dentaire      = Column(String(20), nullable=True)
    difficulte_respiratoire = Column(String(20), nullable=True)

    # Bilan (optionnel) 
    biochimie     = Column(Text, nullable=True)
    bilan_hepatique = Column(Text, nullable=True)
    hemostase     = Column(Text, nullable=True)
    nfs           = Column(Text, nullable=True)

    # Statut dossier 
    statut = Column(
        SQLEnum(StatutDossierEnum),
        default=StatutDossierEnum.NOUVEAU,
    )

    # Clés étrangères 
    specialiste_id = Column(
        Integer, ForeignKey("users.id"), nullable=False
    )

    # Timestamps 
    date_creation = Column(DateTime, server_default=func.now())
    date_modif    = Column(
        DateTime,
        server_default=func.now(),
        onupdate=func.now(),
    )

    # Relations 
    specialiste = relationship(
        "User",
        back_populates="dossiers_crees",
        foreign_keys=[specialiste_id],
    )
    photos    = relationship("Photo", back_populates="patient")
    rapport   = relationship(
        "Rapport", back_populates="patient", uselist=False
    )