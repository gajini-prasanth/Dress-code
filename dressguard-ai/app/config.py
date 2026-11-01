import os
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    APP_NAME: str = "DressGuard AI Detection Microservice"
    VERSION: str = "1.0.0"
    HOST: str = "0.0.0.0"
    PORT: int = 8000
    
    # AI Model Settings
    CONFIDENCE_THRESHOLD: float = 0.50
    UNCERTAINTY_THRESHOLD: float = 0.65
    WEIGHTS_PATH: str = os.path.join(os.path.dirname(os.path.dirname(__file__)), "weights", "yolo11n.pt")
    RESULTS_DIR: str = os.path.join(os.path.dirname(os.path.dirname(__file__)), "results")
    
    # Required Uniform Classes for Compliance
    REQUIRED_CLASSES: list = ["uniform_shirt", "uniform_trouser", "id_card"]
    
    class Config:
        env_file = ".env"

settings = Settings()

