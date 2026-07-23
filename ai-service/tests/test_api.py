from io import BytesIO
from pathlib import Path

import torch
from torch import nn
from fastapi.testclient import TestClient
from PIL import Image

from app.api import predict as predict_module
from app.main import app
from app.model_loader import LoadedModel, ModelLoadError
from app.services.plant_disease_service import PlantDiseaseService


client = TestClient(app)


class MissingModelLoader:
    def load(self):
        raise ModelLoadError('FarmMind AI model not found at models/best_model.pth')


class TinyTomatoModel(nn.Module):
    def forward(self, inputs):
        batch_size = inputs.shape[0]
        logits = torch.zeros((batch_size, 10), dtype=torch.float32)
        logits[:, 9] = 8.0
        return logits


class StaticModelLoader:
    def load(self):
        return LoadedModel(
            model=TinyTomatoModel(),
            class_names=[
                'Tomato___Bacterial_spot',
                'Tomato___Early_blight',
                'Tomato___Late_blight',
                'Tomato___Leaf_Mold',
                'Tomato___Septoria_leaf_spot',
                'Tomato___Spider_mites Two-spotted_spider_mite',
                'Tomato___Target_Spot',
                'Tomato___Tomato_Yellow_Leaf_Curl_Virus',
                'Tomato___Tomato_mosaic_virus',
                'Tomato___healthy',
            ],
            device=torch.device('cpu'),
            model_path=Path('models/best_model.pth'),
            architecture='efficientnet_b3',
            image_size=224,
        )


def _image_bytes() -> bytes:
    buffer = BytesIO()
    Image.new('RGB', (320, 320), color=(40, 140, 60)).save(buffer, format='JPEG')
    return buffer.getvalue()


def test_healthcheck():
    response = client.get('/')

    assert response.status_code == 200
    assert response.json()['status'] == 'running'


def test_predict_with_valid_image(monkeypatch):
    service = PlantDiseaseService(model_loader=StaticModelLoader())
    monkeypatch.setattr(predict_module, 'diagnosis_service', service)

    response = client.post(
        '/api/predict',
        files={'image': ('leaf.jpg', _image_bytes(), 'image/jpeg')},
    )

    assert response.status_code == 200
    assert response.json()['diseaseName'] == 'Tomate saine'
    assert response.json()['confidence'] > 90
    assert 'Tomato___healthy' in response.json()['probabilities']


def test_predict_rejects_invalid_file():
    response = client.post(
        '/api/predict',
        files={'image': ('notes.txt', b'not an image', 'text/plain')},
    )

    assert response.status_code == 400


def test_predict_rejects_invalid_image_bytes(monkeypatch):
    service = PlantDiseaseService(model_loader=MissingModelLoader())
    monkeypatch.setattr(predict_module, 'diagnosis_service', service)

    response = client.post(
        '/api/predict',
        files={'image': ('leaf.jpg', b'not an image', 'image/jpeg')},
    )

    assert response.status_code == 400
    assert response.json()['detail'] == 'Uploaded file is not a valid image'


def test_missing_model_returns_503(monkeypatch):
    service = PlantDiseaseService(model_loader=MissingModelLoader())
    monkeypatch.setattr(predict_module, 'diagnosis_service', service)

    response = client.post(
        '/api/predict',
        files={'image': ('leaf.jpg', _image_bytes(), 'image/jpeg')},
    )

    assert response.status_code == 503
    assert 'model could not be loaded' in response.json()['detail']
