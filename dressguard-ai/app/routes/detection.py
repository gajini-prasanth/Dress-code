from fastapi import APIRouter, File, UploadFile, HTTPException
from app.models.schemas import DetectionResponse
from app.services.detection_service import DetectionService

router = APIRouter(prefix="/api/v1/detection", tags=["AI Detection"])
detection_service = DetectionService()


@router.post("/analyze", response_model=DetectionResponse)
async def analyze_student_image(file: UploadFile = File(...)):
    if not file.content_type or not file.content_type.startswith("image/"):
        raise HTTPException(status_code=400, detail="Upload a valid image file.")

    image_bytes = await file.read()
    await file.close()

    if not image_bytes:
        raise HTTPException(status_code=400, detail="Uploaded image is empty.")
    if len(image_bytes) > 15 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="Image file exceeds 15MB limit.")

    try:
        return detection_service.analyze_image(image_bytes)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except Exception as exc:
        raise HTTPException(status_code=500, detail="Image analysis failed.") from exc
