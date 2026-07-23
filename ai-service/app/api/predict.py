from fastapi import APIRouter, File, HTTPException, UploadFile

from app.models.diagnosis_response import DiagnosisResponse
from app.model_loader import ModelLoadError
from app.predictor import InvalidImageError
from app.services.plant_disease_service import PlantDiseaseService

router = APIRouter(prefix='/api', tags=['Diagnosis'])
diagnosis_service = PlantDiseaseService()


@router.post('/predict', response_model=DiagnosisResponse)
async def predict(image: UploadFile = File(...)) -> DiagnosisResponse:
    if image.content_type is None or not image.content_type.startswith('image/'):
        raise HTTPException(status_code=400, detail='Uploaded file must be an image')
    try:
        return await diagnosis_service.predict(image)
    except InvalidImageError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    except ModelLoadError as exc:
        raise HTTPException(
            status_code=503,
            detail=f'FarmMind AI model could not be loaded: {exc}',
        ) from exc
