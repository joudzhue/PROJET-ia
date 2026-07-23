import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.predict import router as predict_router
from app.api.predict import diagnosis_service

logging.basicConfig(level=logging.INFO)


@asynccontextmanager
async def lifespan(app: FastAPI):
    diagnosis_service.predictor.model_loader.load()
    yield

app = FastAPI(
    title='FarmMind AI Service',
    version='0.1.0',
    lifespan=lifespan,
)

@app.get('/')
def healthcheck() -> dict[str, str]:
    return {
        'service': 'FarmMind AI Service',
        'status': 'running',
    }

app.include_router(predict_router)
