from io import BytesIO

from app.models.diagnosis_response import DiagnosisResponse
from app.predictor import InvalidImageError
from app.predictor import Predictor
from fastapi import UploadFile
from PIL import Image, UnidentifiedImageError


class PlantDiseaseService:
    def __init__(
        self,
        predictor: Predictor | None = None,
        model_loader: object | None = None,
    ) -> None:
        self.predictor = predictor or Predictor(model_loader=model_loader)

    async def predict(self, image: UploadFile) -> DiagnosisResponse:
        image_bytes = await image.read()
        self._validate_image(image_bytes)
        prediction = self.predictor.predict(image_bytes)

        return DiagnosisResponse(
            diseaseName=str(prediction['diseaseName']),
            confidence=float(prediction['confidence']),
            probabilities=dict(prediction['probabilities']),
            description=str(prediction['description']),
            treatment=str(prediction['treatment']),
        )

    def _validate_image(self, image_bytes: bytes) -> None:
        try:
            Image.open(BytesIO(image_bytes)).verify()
        except (OSError, UnidentifiedImageError) as exc:
            raise InvalidImageError('Uploaded file is not a valid image') from exc
