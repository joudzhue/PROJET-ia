import hashlib
from io import BytesIO
from dataclasses import dataclass

from PIL import Image
import torch
from torchvision import transforms


@dataclass(frozen=True)
class ImageFeatures:
    fingerprint: int
    size_bytes: int
    filename: str | None


@dataclass(frozen=True)
class VisualHealthProfile:
    green_ratio: float
    lesion_ratio: float

    @property
    def healthy_score(self) -> float:
        green_score = min(self.green_ratio / 0.45, 1.0)
        lesion_penalty = min(self.lesion_ratio / 0.18, 1.0)
        return max(0.0, min(1.0, green_score * (1.0 - lesion_penalty)))


class ImagePreprocessor:
    _inference_transform = transforms.Compose(
        [
            transforms.Resize((224, 224)),
            transforms.ToTensor(),
            transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
        ]
    )

    def extract_features(self, image_bytes: bytes, filename: str | None = None) -> ImageFeatures:
        hash_input = image_bytes + (filename or '').encode('utf-8')
        digest = hashlib.sha256(hash_input).hexdigest()

        return ImageFeatures(
            fingerprint=int(digest[:12], 16),
            size_bytes=len(image_bytes),
            filename=filename,
        )

    def to_tensor(self, image_bytes: bytes) -> torch.Tensor:
        image = Image.open(BytesIO(image_bytes)).convert('RGB')
        return self._inference_transform(image)

    def analyze_visual_health(self, image_bytes: bytes) -> VisualHealthProfile:
        image = Image.open(BytesIO(image_bytes)).convert('RGB')
        image.thumbnail((256, 256))
        pixels = list(image.getdata())
        if not pixels:
            return VisualHealthProfile(green_ratio=0.0, lesion_ratio=1.0)

        green_pixels = 0
        lesion_pixels = 0

        for red, green, blue in pixels:
            max_channel = max(red, green, blue)
            min_channel = min(red, green, blue)
            saturation = 0 if max_channel == 0 else (max_channel - min_channel) / max_channel

            is_leaf_green = (
                green > red * 1.08
                and green > blue * 1.08
                and green >= 55
                and saturation >= 0.18
            )
            is_yellow_or_brown = (
                red >= 80
                and green >= 55
                and blue <= 110
                and red >= blue * 1.25
                and green >= blue * 1.15
            )
            is_dark_lesion = max_channel <= 70 and saturation >= 0.12

            if is_leaf_green:
                green_pixels += 1
            if is_yellow_or_brown or is_dark_lesion:
                lesion_pixels += 1

        total_pixels = len(pixels)
        return VisualHealthProfile(
            green_ratio=green_pixels / total_pixels,
            lesion_ratio=lesion_pixels / total_pixels,
        )
