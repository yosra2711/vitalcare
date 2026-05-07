#  VitalCare — Configuration globale
#  Lit le fichier .env et expose les settings


from pydantic_settings import BaseSettings
from typing import Optional


class Settings(BaseSettings):
    # Base de données 
    DATABASE_URL: str

    # JWT 
    SECRET_KEY: str
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7

    # Sécurité login 
    MAX_TENTATIVES_LOGIN: int = 3
    BLOCAGE_DUREE_MINUTES: int = 5

    # Upload 
    UPLOAD_DIR: str = "uploads/patients"
    MAX_FILE_SIZE_MB: int = 10

    # App 
    APP_NAME: str = "VitalCare API"
    APP_VERSION: str = "1.0.0"
    DEBUG: bool = True

    class Config:
        env_file = ".env"
        case_sensitive = True


# Instance unique importée partout
settings = Settings()