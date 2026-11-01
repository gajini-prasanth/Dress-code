from pydantic import BaseModel
from typing import List, Optional

class DetectionItem(BaseModel):
    class_name: str
    confidence: float
    status: str  # DETECTED, NOT_DETECTED, UNCERTAIN
    bbox: Optional[List[float]] = None  # [x1, y1, x2, y2]

class DetectionResponse(BaseModel):
    success: bool
    image_id: str
    overall_status: str  # COMPLIANT, POTENTIAL_VIOLATION, REQUIRES_REVIEW
    confidence: float
    is_demo_mode: bool
    detections: List[DetectionItem]
    annotated_image: Optional[str] = None
    message: str

