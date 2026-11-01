import cv2
import numpy as np
import os
import uuid
from PIL import Image
import io
from app.config import settings

class ImageService:
    @staticmethod
    def read_image_from_bytes(image_bytes: bytes) -> np.ndarray:
        image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        return cv2.cvtColor(np.array(image), cv2.COLOR_RGB2BGR)

    @staticmethod
    def save_annotated_image(image: np.ndarray, detections: list, image_id: str) -> str:
        os.makedirs(settings.RESULTS_DIR, exist_ok=True)
        filename = f"{image_id}.jpg"
        filepath = os.path.join(settings.RESULTS_DIR, filename)

        annotated = image.copy()
        for det in detections:
            if det.bbox and len(det.bbox) == 4:
                x1, y1, x2, y2 = [int(v) for v in det.bbox]
                label = f"{det.class_name} ({det.confidence*100:.1f}%)"
                
                # Green for compliant/detected, Red for violation/not detected
                color = (0, 200, 0) if det.status == "DETECTED" else (0, 0, 220)
                if det.status == "UNCERTAIN":
                    color = (0, 165, 255) # Orange

                cv2.rectangle(annotated, (x1, y1), (x2, y2), color, 3)
                
                # Draw text background
                (tw, th), _ = cv2.getTextSize(label, cv2.FONT_HERSHEY_SIMPLEX, 0.6, 2)
                cv2.rectangle(annotated, (x1, y1 - 25), (x1 + tw, y1), color, -1)
                cv2.putText(annotated, label, (x1, y1 - 6), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (255, 255, 255), 2)

        cv2.imwrite(filepath, annotated)
        return f"/results/{filename}"

