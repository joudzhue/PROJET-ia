import json
import logging
import os
from dataclasses import dataclass
from pathlib import Path

import torch
from torch import nn
from torchvision import models

MODELS_DIR = Path('models')
BEST_MODEL_PATH = MODELS_DIR / 'best_model.pth'
CLASS_NAMES_PATH = MODELS_DIR / 'class_names.json'
DEFAULT_IMAGE_SIZE = 224
EXPECTED_CLASS_COUNT = 10

logger = logging.getLogger(__name__)


class ModelLoadError(RuntimeError):
    pass


@dataclass(frozen=True)
class LoadedModel:
    model: nn.Module
    class_names: list[str]
    device: torch.device
    model_path: Path
    architecture: str
    image_size: int


class ModelLoader:
    def __init__(
        self,
        best_model_path: Path | None = None,
        class_names_path: Path | None = None,
    ) -> None:
        self.best_model_path = best_model_path or Path(
            os.getenv('MODEL_PATH', str(BEST_MODEL_PATH))
        )
        self.class_names_path = class_names_path or Path(
            os.getenv('CLASS_NAMES_PATH', str(CLASS_NAMES_PATH))
        )
        self._loaded_model: LoadedModel | None = None

    def load(self) -> LoadedModel:
        if self._loaded_model is not None:
            return self._loaded_model

        model_path = self._resolve_model_path()
        if model_path is None:
            raise ModelLoadError(f'FarmMind AI model not found at {self.best_model_path}')

        try:
            checkpoint = torch.load(model_path, map_location='cpu', weights_only=False)
            if not isinstance(checkpoint, dict):
                raise ModelLoadError('Checkpoint must be a dictionary')

            state_dict = checkpoint.get('model_state_dict')
            if state_dict is None:
                raise ModelLoadError('Checkpoint missing "model_state_dict"')

            class_names = self._load_class_names(checkpoint)
            if len(class_names) != EXPECTED_CLASS_COUNT:
                raise ModelLoadError(
                    f'Expected {EXPECTED_CLASS_COUNT} tomato classes, got {len(class_names)}'
                )
            architecture = self._normalize_architecture(
                str(checkpoint.get('architecture', 'efficientnet_b3'))
            )
            checkpoint_image_size = int(checkpoint.get('image_size', DEFAULT_IMAGE_SIZE))
            if checkpoint_image_size != DEFAULT_IMAGE_SIZE:
                raise ModelLoadError(
                    f'Expected image_size={DEFAULT_IMAGE_SIZE}, got {checkpoint_image_size}'
                )
            image_size = checkpoint_image_size
            model = self._build_model(
                architecture=architecture,
                num_classes=len(class_names),
            )
            model.load_state_dict(state_dict)

            device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
            model.to(device)
            model.eval()

            self._loaded_model = LoadedModel(
                model=model,
                class_names=class_names,
                device=device,
                model_path=model_path,
                architecture=architecture,
                image_size=image_size,
            )
            logger.info(
                'FarmMind AI predictor active: predictor=real_model path=%s architecture=%s image_size=%s classes=%s device=%s',
                model_path,
                architecture,
                image_size,
                len(class_names),
                device,
            )
            return self._loaded_model
        except Exception as exc:
            logger.exception('Failed to load FarmMind AI model from %s', model_path)
            if isinstance(exc, ModelLoadError):
                raise
            raise ModelLoadError(str(exc)) from exc

    def _resolve_model_path(self) -> Path | None:
        if self.best_model_path.exists():
            return self.best_model_path

        return None

    def _load_class_names(self, checkpoint: dict[str, object]) -> list[str]:
        if not self.class_names_path.exists():
            raise FileNotFoundError(
                f'Class names file not found: {self.class_names_path}'
            )

        with self.class_names_path.open('r', encoding='utf-8') as file:
            class_names = json.load(file)

        if not isinstance(class_names, list) or not class_names:
            raise ValueError('class_names.json must contain a non-empty list')

        return [str(class_name) for class_name in class_names]

    def _build_model(self, architecture: str, num_classes: int) -> nn.Module:
        if architecture == 'efficientnet_b3':
            model = models.efficientnet_b3(weights=None)
            in_features = model.classifier[1].in_features
            model.classifier[1] = nn.Linear(in_features, num_classes)
            return model

        if architecture == 'efficientnet_b0':
            model = models.efficientnet_b0(weights=None)
            in_features = model.classifier[1].in_features
            model.classifier[1] = nn.Linear(in_features, num_classes)
            return model

        if architecture == 'mobilenet_v3_small':
            model = models.mobilenet_v3_small(weights=None)
            in_features = model.classifier[3].in_features
            model.classifier[3] = nn.Linear(in_features, num_classes)
            return model

        raise ValueError(f'Unsupported model architecture: {architecture}')

    def _normalize_architecture(self, architecture: str) -> str:
        normalized = architecture.lower().replace('-', '_')
        if normalized in {'efficientnet_b3', 'efficientnetb3', 'b3'}:
            return 'efficientnet_b3'
        if normalized in {'efficientnet_b0', 'efficientnetb0', 'b0'}:
            return 'efficientnet_b0'
        if normalized in {'mobilenet_v3_small', 'mobilenetv3_small'}:
            return 'mobilenet_v3_small'
        return normalized
