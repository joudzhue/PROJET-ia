from io import BytesIO

import torch
from PIL import Image, UnidentifiedImageError
from torchvision import transforms

from app.ai.class_names import get_disease_class_by_name
from app.model_loader import LoadedModel, ModelLoader


class InvalidImageError(ValueError):
    pass


class Predictor:
    def __init__(self, model_loader: ModelLoader | None = None) -> None:
        self.model_loader = model_loader or ModelLoader()

    def is_available(self) -> bool:
        return self.model_loader.load() is not None

    @torch.no_grad()
    def predict(self, image_bytes: bytes) -> dict[str, object]:
        loaded_model = self.model_loader.load()

        image_tensor = self._preprocess(
            image_bytes=image_bytes,
            image_size=loaded_model.image_size,
        ).to(loaded_model.device)
        outputs = loaded_model.model(image_tensor.unsqueeze(0))
        probabilities_tensor = torch.softmax(outputs, dim=1).squeeze(0)
        probabilities = self._probabilities(
            probabilities_tensor=probabilities_tensor,
            class_names=loaded_model.class_names,
        )
        predicted_index = int(torch.argmax(probabilities_tensor).item())
        class_name = loaded_model.class_names[predicted_index]
        confidence = round(float(probabilities_tensor[predicted_index].item()) * 100, 2)
        disease_class = get_disease_class_by_name(class_name)

        return {
            'diseaseName': disease_class.name,
            'confidence': confidence,
            'probabilities': probabilities,
            'description': disease_class.description,
            'treatment': disease_class.treatment,
            'modelPath': str(loaded_model.model_path),
            'architecture': loaded_model.architecture,
            'imageSize': loaded_model.image_size,
        }

    def _preprocess(self, image_bytes: bytes, image_size: int) -> torch.Tensor:
        try:
            image = Image.open(BytesIO(image_bytes)).convert('RGB')
        except UnidentifiedImageError as exc:
            raise InvalidImageError('Uploaded file is not a valid image') from exc

        transform = transforms.Compose(
            [
                transforms.Resize((image_size, image_size)),
                transforms.ToTensor(),
                transforms.Normalize(
                    mean=[0.485, 0.456, 0.406],
                    std=[0.229, 0.224, 0.225],
                ),
            ]
        )
        return transform(image)

    def _probabilities(
        self,
        probabilities_tensor: torch.Tensor,
        class_names: list[str],
    ) -> dict[str, float]:
        return {
            class_name: round(float(probability.item()) * 100, 2)
            for class_name, probability in zip(class_names, probabilities_tensor)
        }
