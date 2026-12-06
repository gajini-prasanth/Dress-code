import os
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    APP_NAME: str = "DressGuard AI Detection Microservice"
    VERSION: str = "1.0.0"
    HOST: str = "0.0.0.0"
    PORT: int = int(os.getenv("PORT", "8000"))

    CONFIDENCE_THRESHOLD: float = 0.50
    UNCERTAINTY_THRESHOLD: float = 0.65
    WEIGHTS_PATH: str = os.getenv(
        "WEIGHTS_PATH",
        os.path.join(os.path.dirname(os.path.dirname(__file__)), "weights", "yolo11n.pt"),
    )
    RESULTS_DIR: str = os.getenv(
        "RESULTS_DIR",
        os.path.join(os.path.dirname(os.path.dirname(__file__)), "results"),
    )
    REQUIRED_CLASSES: list[str] = ["uniform_shirt", "uniform_trouser", "id_card"]

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
