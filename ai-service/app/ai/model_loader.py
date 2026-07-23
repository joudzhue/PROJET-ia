from dataclasses import dataclass
from pathlib import Path

import torch
from torch import nn
from torchvision import models

DEFAULT_MODEL_PATH = Path('models/plant_disease_model.pth')


@dataclass(frozen=True)
class ModelStatus:
    available: bool
    path: Path
    framework: str | None = None


@dataclass(frozen=True)
class ModelBundle:
    model: nn.Module
    class_names: list[str]
    device: torch.device
    architecture: str


class ModelLoader:
    def __init__(self, model_path: Path = DEFAULT_MODEL_PATH) -> None:
        self.model_path = model_path
        self._bundle: ModelBundle | None = None

    def status(self) -> ModelStatus:
        if not self.model_path.exists():
            return ModelStatus(available=False, path=self.model_path)

        return ModelStatus(
            available=True,
            path=self.model_path,
            framework=self._framework_from_suffix(self.model_path.suffix),
        )

    def load(self) -> ModelBundle | None:
        if self._bundle is not None:
            return self._bundle

        status = self.status()
        if not status.available:
            return None

        checkpoint = torch.load(self.model_path, map_location='cpu', weights_only=False)
        class_names = list(checkpoint['class_names'])
        architecture = str(checkpoint.get('architecture', 'efficientnet_b0'))
        model = self._build_model(num_classes=len(class_names), architecture=architecture)
        model.load_state_dict(checkpoint['model_state_dict'])
        device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
        model.to(device)
        model.eval()

        self._bundle = ModelBundle(
            model=model,
            class_names=class_names,
            device=device,
            architecture=architecture,
        )
        return self._bundle

    def _build_model(self, num_classes: int, architecture: str) -> nn.Module:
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

    def _framework_from_suffix(self, suffix: str) -> str:
        match suffix.lower():
            case '.onnx':
                return 'onnx'
            case '.pt' | '.pth':
                return 'pytorch'
            case '.keras' | '.h5':
                return 'tensorflow'
            case _:
                return 'unknown'
