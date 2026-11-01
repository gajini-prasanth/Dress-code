import os
import uuid
import numpy as np
from app.config import settings
from app.models.schemas import DetectionItem, DetectionResponse
from app.services.image_service import ImageService

class DetectionService:
    def __init__(self):
        self.model = None
        self.is_custom_model_loaded = False
        self._load_model()

    def _load_model(self):
        """Loads custom YOLOv11 if present; otherwise prepares simulated mode with clear indicators."""
        if os.path.exists(settings.WEIGHTS_PATH):
            try:
                from ultralytics import YOLO
                self.model = YOLO(settings.WEIGHTS_PATH)
                self.is_custom_model_loaded = True
                print(f"[AI Service] Loaded YOLOv11 model weights from {settings.WEIGHTS_PATH}")
            except Exception as e:
                print(f"[AI Service] Warning: Could not initialize YOLO weights: {e}")
                self.is_custom_model_loaded = False
        else:
            print("[AI Service] Note: Custom weights not found. Microservice will run in transparent DEMO/SIMULATED mode.")

    def analyze_image(self, image_bytes: bytes) -> DetectionResponse:
        image_id = f"IMG_{uuid.uuid4().hex[:8].upper()}"
        cv_img = ImageService.read_image_from_bytes(image_bytes)
        height, width, _ = cv_img.shape

        if self.is_custom_model_loaded and self.model is not None:
            return self._run_yolo_inference(cv_img, image_id)
        else:
            return self._run_demo_simulation(cv_img, image_id, height, width)

    def _run_yolo_inference(self, cv_img: np.ndarray, image_id: str) -> DetectionResponse:
        results = self.model(cv_img, conf=settings.CONFIDENCE_THRESHOLD)[0]
        detections = []
        found_classes = set()

        for box in results.boxes:
            cls_id = int(box.cls[0].item())
            cls_name = self.model.names.get(cls_id, f"class_{cls_id}")
            conf = float(box.conf[0].item())
            coords = box.xyxy[0].tolist()

            status = "DETECTED" if conf >= settings.UNCERTAINTY_THRESHOLD else "UNCERTAIN"
            found_classes.add(cls_name)

            detections.append(DetectionItem(
                class_name=cls_name,
                confidence=round(conf, 4),
                status=status,
                bbox=[round(c, 2) for c in coords]
            ))

        # Check required classes without false negative jumping
        for req in settings.REQUIRED_CLASSES:
            if req not in found_classes:
                detections.append(DetectionItem(
                    class_name=req,
                    confidence=0.0,
                    status="NOT_DETECTED",
                    bbox=None
                ))

        overall_status, avg_conf = self._evaluate_compliance(detections)
        annotated_path = ImageService.save_annotated_image(cv_img, detections, image_id)

        return DetectionResponse(
            success=True,
            image_id=image_id,
            overall_status=overall_status,
            confidence=avg_conf,
            is_demo_mode=False,
            detections=detections,
            annotated_image=annotated_path,
            message="YOLOv11 custom model inference completed"
        )

    def _run_demo_simulation(self, cv_img: np.ndarray, image_id: str, h: int, w: int) -> DetectionResponse:
        """
        Demo simulation mode clearly marked as SIMULATED.
        Generates realistic student posture bounding boxes (shirt, trouser, id_card).
        """
        # Bounding boxes relative to uploaded image dimensions
        shirt_box = [w * 0.20, h * 0.18, w * 0.80, h * 0.58]
        trouser_box = [w * 0.22, h * 0.55, w * 0.78, h * 0.92]
        id_box = [w * 0.40, h * 0.28, w * 0.60, h * 0.40]

        # Analyze average color/luminance to create deterministic realistic demo outcomes
        avg_brightness = np.mean(cv_img)
        has_id_card = avg_brightness > 70  # Deterministic variation based on image

        detections = [
            DetectionItem(
                class_name="uniform_shirt",
                confidence=0.92,
                status="DETECTED",
                bbox=[round(b, 2) for b in shirt_box]
            ),
            DetectionItem(
                class_name="uniform_trouser",
                confidence=0.88,
                status="DETECTED",
                bbox=[round(b, 2) for b in trouser_box]
            )
        ]

        if has_id_card:
            detections.append(DetectionItem(
                class_name="id_card",
                confidence=0.91,
                status="DETECTED",
                bbox=[round(b, 2) for b in id_box]
            ))
            overall_status = "COMPLIANT"
            message = "[DEMO SIMULATION] Student is fully compliant with uniform standards."
        else:
            detections.append(DetectionItem(
                class_name="id_card",
                confidence=0.35,
                status="NOT_DETECTED",
                bbox=None
            ))
            overall_status = "POTENTIAL_VIOLATION"
            message = "[DEMO SIMULATION] Potential violation detected: Mandatory ID card not visible."

        annotated_path = ImageService.save_annotated_image(cv_img, detections, image_id)

        return DetectionResponse(
            success=True,
            image_id=image_id,
            overall_status=overall_status,
            confidence=0.90,
            is_demo_mode=True,
            detections=detections,
            annotated_image=annotated_path,
            message=message
        )

    def _evaluate_compliance(self, detections: list) -> tuple:
        violations = [d for d in detections if d.status == "NOT_DETECTED"]
        uncertain = [d for d in detections if d.status == "UNCERTAIN"]
        detected = [d for d in detections if d.status == "DETECTED"]

        avg_conf = np.mean([d.confidence for d in detected]) if detected else 0.5

        if violations:
            return "POTENTIAL_VIOLATION", round(float(avg_conf), 2)
        elif uncertain:
            return "REQUIRES_REVIEW", round(float(avg_conf), 2)
        else:
            return "COMPLIANT", round(float(avg_conf), 2)

