from __future__ import annotations

import hashlib
import json
import random
from collections import Counter, defaultdict
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

from PIL import Image, UnidentifiedImageError


IMAGE_EXTENSIONS = {'.jpg', '.jpeg', '.png', '.bmp', '.webp'}


@dataclass(frozen=True)
class ImageSample:
    path: Path
    class_name: str
    label: int


def discover_classes(dataset_dir: Path) -> list[str]:
    classes = sorted(
        item.name
        for item in dataset_dir.iterdir()
        if item.is_dir() and not item.name.startswith('.')
    )
    if not classes:
        raise ValueError(f'No class folders found in {dataset_dir}')
    return classes


def build_samples(dataset_dir: Path, class_names: list[str]) -> list[ImageSample]:
    samples: list[ImageSample] = []
    class_to_index = {class_name: index for index, class_name in enumerate(class_names)}
    for class_name in class_names:
        class_dir = dataset_dir / class_name
        for image_path in sorted(class_dir.rglob('*')):
            if image_path.suffix.lower() in IMAGE_EXTENSIONS:
                samples.append(
                    ImageSample(
                        path=image_path,
                        class_name=class_name,
                        label=class_to_index[class_name],
                    )
                )
    if not samples:
        raise ValueError(f'No images found in {dataset_dir}')
    return samples


def validate_images(samples: Iterable[ImageSample]) -> tuple[list[ImageSample], list[Path]]:
    valid_samples: list[ImageSample] = []
    invalid_paths: list[Path] = []
    for sample in samples:
        try:
            with Image.open(sample.path) as image:
                image.verify()
            valid_samples.append(sample)
        except (OSError, UnidentifiedImageError):
            invalid_paths.append(sample.path)
    return valid_samples, invalid_paths


def file_hash(path: Path, chunk_size: int = 1024 * 1024) -> str:
    digest = hashlib.sha256()
    with path.open('rb') as file:
        for chunk in iter(lambda: file.read(chunk_size), b''):
            digest.update(chunk)
    return digest.hexdigest()


def find_duplicates(samples: Iterable[ImageSample]) -> dict[str, list[Path]]:
    by_hash: dict[str, list[Path]] = defaultdict(list)
    for sample in samples:
        by_hash[file_hash(sample.path)].append(sample.path)
    return {key: paths for key, paths in by_hash.items() if len(paths) > 1}


def class_distribution(samples: Iterable[ImageSample]) -> dict[str, int]:
    return dict(Counter(sample.class_name for sample in samples))


def stratified_split(
    samples: list[ImageSample],
    train_ratio: float = 0.7,
    validation_ratio: float = 0.15,
    seed: int = 42,
) -> tuple[list[ImageSample], list[ImageSample], list[ImageSample]]:
    if train_ratio <= 0 or validation_ratio <= 0 or train_ratio + validation_ratio >= 1:
        raise ValueError('Ratios must satisfy train > 0, validation > 0, train + validation < 1')

    rng = random.Random(seed)
    by_class: dict[str, list[ImageSample]] = defaultdict(list)
    for sample in samples:
        by_class[sample.class_name].append(sample)

    train: list[ImageSample] = []
    validation: list[ImageSample] = []
    test: list[ImageSample] = []

    for class_samples in by_class.values():
        rng.shuffle(class_samples)
        total = len(class_samples)
        train_end = max(1, int(total * train_ratio))
        validation_end = min(total, train_end + max(1, int(total * validation_ratio)))
        train.extend(class_samples[:train_end])
        validation.extend(class_samples[train_end:validation_end])
        test.extend(class_samples[validation_end:])

    rng.shuffle(train)
    rng.shuffle(validation)
    rng.shuffle(test)
    return train, validation, test


def compute_class_weights(samples: Iterable[ImageSample], num_classes: int) -> list[float]:
    counts = Counter(sample.label for sample in samples)
    total = sum(counts.values())
    if total == 0:
        return [1.0] * num_classes
    return [total / (num_classes * max(counts.get(index, 1), 1)) for index in range(num_classes)]


def save_class_names(class_names: list[str], output_path: Path) -> None:
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(json.dumps(class_names, indent=2), encoding='utf-8')


def print_dataset_report(samples: list[ImageSample], duplicates: dict[str, list[Path]], invalid_paths: list[Path]) -> None:
    print(f'Total valid images: {len(samples)}')
    print('Class distribution:')
    for class_name, count in sorted(class_distribution(samples).items()):
        print(f'  - {class_name}: {count}')
    print(f'Invalid images: {len(invalid_paths)}')
    print(f'Duplicate groups: {len(duplicates)}')
