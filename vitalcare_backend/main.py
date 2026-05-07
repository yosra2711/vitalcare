#  VitalCare — Point d'entrée FastAPI

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import os

from app.core.config import settings
from app.core.database import engine, Base

# Import tous les modèles pour qu'Alembic les détecte 
from app.models import user, patient, photo, rapport, notification

# Import routers 
from app.routers import auth

# Crée les dossiers d'upload 
os.makedirs(settings.UPLOAD_DIR, exist_ok=True)

# Crée les tables (dev uniquement) 
# En production, utiliser Alembic
Base.metadata.create_all(bind=engine)

# Initialise FastAPI 
app = FastAPI(
    title=settings.APP_NAME,
    version=settings.APP_VERSION,
    description="API Backend — Application VitalCare · EPS Taher Sfar Mahdia",
    docs_url="/docs",       # Swagger UI
    redoc_url="/redoc",     # ReDoc
)

# CORS — autorise Flutter web + mobile 
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Fichiers statiques (photos) 
app.mount(
    "/uploads",
    StaticFiles(directory="uploads"),
    name="uploads",
)

# Enregistre les routers 
app.include_router(auth.router)

# Route racine 
@app.get("/", tags=["Santé"])
def health_check():
    return {
        "status":  "✅ VitalCare API opérationnelle",
        "version": settings.APP_VERSION,
        "docs":    "/docs",
    }
@app.get("/")
def read_root():
    return {"message": "VitalCare API running"}