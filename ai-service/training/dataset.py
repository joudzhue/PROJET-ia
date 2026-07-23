from __future__ import annotations

from dataclasses import dataclass
from random import Random
from pathlib import Path

from PIL import Image
from torch.utils.data import Dataset


IMAGE_EXTENSIONS = {'.jpg', '.jpeg', '.png', '.bmp', '.webp'}


@dataclass(frozen=True)
class ImageSample:
    path: Path
    label: int


class PlantVillageDataset(Dataset[tuple[object, int]]):
    def __init__(self, samples: list[ImageSample], transform: object | None = None) -> None:
        self.samples = samples
        self.transform = transform

    def __len__(self) -> int:
        return len(self.samples)

    def __getitem__(self, index: int) -> tuple[object, int]:
        sample = self.samples[index]
        image = Image.open(sample.path).convert('RGB')

        if self.transform is not None:
            image = self.transform(image)

        return image, sample.label


def discover_classes(dataset_dir: Path) -> list[str]:
    if not dataset_dir.exists():
        raise FileNotFoundError(f'Dataset directory not found: {dataset_dir}')

    class_names = sorted(
        item.name for item in dataset_dir.iterdir() if item.is_dir() and not item.name.startswith('.')
    )
    if not class_names:
        raise ValueError(f'No class folders found in {dataset_dir}')

    return class_names


def build_samples(
    dataset_dir: Path,
    class_names: list[str],
    max_samples_per_class: int | None = None,
    seed: int = 42,
) -> list[ImageSample]:
    samples: list[ImageSample] = []
    random = Random(seed)

    for label, class_name in enumerate(class_names):
        class_dir = dataset_dir / class_name
        class_samples: list[ImageSample] = []
        for image_path in class_dir.rglob('*'):
            if image_path.is_file() and image_path.suffix.lower() in IMAGE_EXTENSIONS:
                class_samples.append(ImageSample(path=image_path, label=label))

        class_samples.sort(key=lambda sample: str(sample.path))
        if max_samples_per_class is not None and len(class_samples) > max_samples_per_class:
            random.shuffle(class_samples)
            class_samples = class_samples[:max_samples_per_class]

        samples.extend(class_samples)

    if not samples:
        raise ValueError(f'No images found in {dataset_dir}')

    return samples


def split_samples(
    samples: list[ImageSample],
    validation_size: float,
    seed: int,
) -> tuple[list[ImageSample], list[ImageSample]]:
    grouped_samples: dict[int, list[ImageSample]] = {}
    for sample in samples:
        grouped_samples.setdefault(sample.label, []).append(sample)

    random = Random(seed)
    train_samples: list[ImageSample] = []
    validation_samples: list[ImageSample] = []

    for class_samples in grouped_samples.values():
        shuffled_samples = list(class_samples)
        random.shuffle(shuffled_samples)
        validation_count = max(1, int(len(shuffled_samples) * validation_size))
        validation_samples.extend(shuffled_samples[:validation_count])
        train_samples.extend(shuffled_samples[validation_count:])

    random.shuffle(train_samples)
    random.shuffle(validation_samples)
    return train_samples, validation_samples
