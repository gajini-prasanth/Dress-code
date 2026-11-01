from fastapi import APIRouter, File, UploadFile, HTTPException
from app.models.schemas import DetectionResponse
from app.services.detection_service import DetectionService

router = APIRouter(prefix="/api/v1/detection", tags=["AI Detection"])
detection_service = DetectionService()

@router.post("/analyze", response_model=DetectionResponse)
async def analyze_student_image(file: UploadFile = File(...)):
    if not file.content_type.startswith("image/"):
        raise HTTPException(status_code=400, detail="Invalid file type. Please upload a valid image file.")

    image_bytes = await file.read()
    if len(image_bytes) > 15 * 1024 * 1024:
        raise HTTPException(status_code=400, detail="Image file exceeds 15MB limit.")

    try:
        response = detection_service.analyze_image(image_bytes)
        return response
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Image analysis failed: {str(e)}")

