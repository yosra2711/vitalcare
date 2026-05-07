#  VitalCare — Modèle Photo Clinique

from sqlalchemy import (
    Column, Integer, String,
    DateTime, ForeignKey, Enum as SQLEnum
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.core.database import Base
import enum


class TypePhotoEnum(str, enum.Enum):
    BOUCHE_FERMEE   = "bouche_fermee"
    BOUCHE_OUVERTE  = "bouche_ouverte"
    MALLAMPATI      = "mallampati"
    NUQUE_REPOS     = "nuque_repos"
    NUQUE_EXTENSION = "nuque_extension"


class Photo(Base):
    __tablename__ = "photos"

    id         = Column(Integer, primary_key=True, index=True)
    patient_id = Column(
        Integer, ForeignKey("patients.id"), nullable=False
    )

    type_photo     = Column(SQLEnum(TypePhotoEnum), nullable=False)
    chemin_fichier = Column(String(500), nullable=False)
    nom_fichier    = Column(String(255), nullable=False)
    taille_bytes   = Column(Integer, nullable=True)

    date_upload = Column(DateTime, server_default=func.now())

    # Relation 
    patient = relationship("Patient", back_populates="photos")