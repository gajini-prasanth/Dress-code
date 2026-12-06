from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import os

from app.config import settings
from app.routes.detection import router as detection_router

app = FastAPI(
    title=settings.APP_NAME,
    version=settings.VERSION,
    description="DressGuard AI Detection Microservice using YOLOv11 & OpenCV",
)

allowed_origins = [
    origin.strip()
    for origin in os.getenv("CORS_ALLOWED_ORIGINS", "").split(",")
    if origin.strip()
]
app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "Accept"],
)

os.makedirs(settings.RESULTS_DIR, exist_ok=True)
app.mount("/results", StaticFiles(directory=settings.RESULTS_DIR), name="results")
app.include_router(detection_router)


@app.get("/health")
def health_check():
    return {"status": "UP", "service": settings.APP_NAME, "version": settings.VERSION}


if __name__ == "__main__":
    import uvicorn

    uvicorn.run("app.main:app", host=settings.HOST, port=settings.PORT)
