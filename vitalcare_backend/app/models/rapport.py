#  VitalCare — Modèle Rapport IA + Décision
#  Tables : rapports, decisions

from sqlalchemy import (
    Column, Integer, String, Float, Boolean,
    DateTime, ForeignKey, Text, Enum as SQLEnum
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import Base
import enum


class RisqueEnum(str, enum.Enum):
    FACILE    = "facile"
    MOYEN     = "moyen"
    DIFFICILE = "difficile"


class DecisionEnum(str, enum.Enum):
    VALIDE      = "valide"
    CONSULTATION = "consultation"


class Rapport(Base):
    __tablename__ = "rapports"

    id         = Column(Integer, primary_key=True, index=True)
    patient_id = Column(
        Integer, ForeignKey("patients.id"), nullable=False
    )

    # Résultats modèles IA 
    mallampati          = Column(String(5), nullable=True)
    asa                 = Column(String(5), nullable=True)
    nyha                = Column(String(5), nullable=True)
    extension_cervicale = Column(String(20), nullable=True)
    etat_dentaire       = Column(String(50), nullable=True)
    risque              = Column(SQLEnum(RisqueEnum), nullable=True)

    # Scores de confiance IA 
    score_mallampati  = Column(Float, nullable=True)
    score_extension   = Column(Float, nullable=True)
    score_dentaire    = Column(Float, nullable=True)
    score_global      = Column(Float, nullable=True)

    # Recommandations 
    recommandations = Column(Text, nullable=True)
    consignes       = Column(Text, nullable=True)
    notes_medecin   = Column(Text, nullable=True)

    # Traçabilité modifications 
    modifie_par_medecin = Column(Boolean, default=False)
    modifie_par_id      = Column(
        Integer, ForeignKey("users.id"), nullable=True
    )
    date_modification   = Column(DateTime, nullable=True)

    # Timestamps 
    date_creation = Column(DateTime, server_default=func.now())

    # Relations 
    patient  = relationship("Patient", back_populates="rapport")
    decision = relationship(
        "Decision", back_populates="rapport", uselist=False
    )


class Decision(Base):
    __tablename__ = "decisions"

    id           = Column(Integer, primary_key=True, index=True)
    rapport_id   = Column(
        Integer, ForeignKey("rapports.id"), nullable=False
    )
    anesthesiste_id = Column(
        Integer, ForeignKey("users.id"), nullable=False
    )

    # Décision 
    type_decision = Column(SQLEnum(DecisionEnum), nullable=False)
    notes         = Column(Text, nullable=True)

    # Timestamps 
    date_decision = Column(DateTime, server_default=func.now())

    # Relations 
    rapport      = relationship("Rapport", back_populates="decision")
    anesthesiste = relationship("User", back_populates="decisions")