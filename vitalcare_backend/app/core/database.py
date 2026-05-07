#  VitalCare — Connexion base de données PostgreSQL
#  SQLAlchemy 2.0 — session par requête

from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
from app.core.config import settings

# Moteur PostgreSQL 
engine = create_engine(
    settings.DATABASE_URL,
    # Pool de connexions — important en production
    pool_size=10,
    max_overflow=20,
    pool_pre_ping=True,   # Vérifie que la connexion est vivante
    echo=settings.DEBUG,  # Log les requêtes SQL si DEBUG=True
)

# Fabrique de sessions 
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
)

# Classe de base pour tous les modèles 
Base = declarative_base()

# Dépendance FastAPI : session par requête 
# Utilisée dans chaque endpoint via Depends(get_db)
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()