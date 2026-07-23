from __future__ import annotations

import argparse
import json
from pathlib import Path

import torch
from torch import nn
from torch.utils.data import DataLoader
from torchvision import models, transforms
from tqdm import tqdm

from dataset import PlantVillageDataset, build_samples, discover_classes, split_samples


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description='Train FarmMind tomato disease classifier.')
    parser.add_argument(
        '--dataset-dir',
        type=Path,
        required=True,
        help='Path to dataset folder containing one subfolder per disease class.',
    )
    parser.add_argument(
        '--output-dir',
        type=Path,
        default=Path('../models'),
        help='Directory where the trained model and class names will be saved.',
    )
    parser.add_argument('--epochs', type=int, default=10)
    parser.add_argument('--batch-size', type=int, default=32)
    parser.add_argument('--learning-rate', type=float, default=1e-4)
    parser.add_argument('--validation-size', type=float, default=0.2)
    parser.add_argument('--seed', type=int, default=42)
    parser.add_argument(
        '--architecture',
        choices=('efficientnet_b0', 'mobilenet_v3_small'),
        default='mobilenet_v3_small',
        help='CNN architecture used for training.',
    )
    parser.add_argument(
        '--max-samples-per-class',
        type=int,
        default=None,
        help='Optional cap to keep CPU training manageable while preserving class balance.',
    )
    parser.add_argument(
        '--pretrained',
        action='store_true',
        help='Use ImageNet pretrained weights. Requires access to the Torch cache.',
    )
    parser.add_argument(
        '--torch-cache-dir',
        type=Path,
        default=Path('.torch-cache'),
        help='Local directory used by Torch to cache pretrained weights.',
    )
    return parser.parse_args()


def build_transforms() -> tuple[transforms.Compose, transforms.Compose]:
    train_transform = transforms.Compose(
        [
            transforms.Resize((256, 256)),
            transforms.RandomResizedCrop(224),
            transforms.RandomHorizontalFlip(),
            transforms.RandomRotation(12),
            transforms.ColorJitter(brightness=0.15, contrast=0.15, saturation=0.15),
            transforms.ToTensor(),
            transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
        ]
    )
    validation_transform = transforms.Compose(
        [
            transforms.Resize((224, 224)),
            transforms.ToTensor(),
            transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
        ]
    )
    return train_transform, validation_transform


def build_model(num_classes: int, pretrained: bool, architecture: str) -> nn.Module:
    if architecture == 'efficientnet_b0':
        weights = models.EfficientNet_B0_Weights.DEFAULT if pretrained else None
        model = models.efficientnet_b0(weights=weights)
        in_features = model.classifier[1].in_features
        model.classifier[1] = nn.Linear(in_features, num_classes)
        return model

    if architecture == 'mobilenet_v3_small':
        weights = models.MobileNet_V3_Small_Weights.DEFAULT if pretrained else None
        model = models.mobilenet_v3_small(weights=weights)
        in_features = model.classifier[3].in_features
        model.classifier[3] = nn.Linear(in_features, num_classes)
        return model

    raise ValueError(f'Unsupported architecture: {architecture}')


def train_one_epoch(
    model: nn.Module,
    dataloader: DataLoader,
    criterion: nn.Module,
    optimizer: torch.optim.Optimizer,
    device: torch.device,
) -> tuple[float, float]:
    model.train()
    total_loss = 0.0
    correct = 0
    total = 0

    for images, labels in tqdm(dataloader, desc='train', leave=False):
        images = images.to(device)
        labels = labels.to(device)

        optimizer.zero_grad()
        outputs = model(images)
        loss = criterion(outputs, labels)
        loss.backward()
        optimizer.step()

        total_loss += loss.item() * labels.size(0)
        correct += (outputs.argmax(dim=1) == labels).sum().item()
        total += labels.size(0)

    return total_loss / total, correct / total


@torch.no_grad()
def evaluate(
    model: nn.Module,
    dataloader: DataLoader,
    criterion: nn.Module,
    device: torch.device,
) -> tuple[float, float]:
    model.eval()
    total_loss = 0.0
    correct = 0
    total = 0

    for images, labels in tqdm(dataloader, desc='validation', leave=False):
        images = images.to(device)
        labels = labels.to(device)

        outputs = model(images)
        loss = criterion(outputs, labels)

        total_loss += loss.item() * labels.size(0)
        correct += (outputs.argmax(dim=1) == labels).sum().item()
        total += labels.size(0)

    return total_loss / total, correct / total


def save_artifacts(
    model: nn.Module,
    class_names: list[str],
    output_dir: Path,
    validation_accuracy: float,
    history: list[dict[str, float | int]],
    architecture: str,
) -> None:
    output_dir.mkdir(parents=True, exist_ok=True)
    model_path = output_dir / 'plant_disease_model.pth'
    classes_path = output_dir / 'class_names.json'
    history_path = output_dir / 'training_history.json'

    torch.save(
        {
            'model_state_dict': model.state_dict(),
            'class_names': class_names,
            'validation_accuracy': validation_accuracy,
            'architecture': architecture,
        },
        model_path,
    )
    classes_path.write_text(json.dumps(class_names, indent=2), encoding='utf-8')
    history_path.write_text(json.dumps(history, indent=2), encoding='utf-8')


def main() -> None:
    args = parse_args()
    torch.manual_seed(args.seed)
    torch.hub.set_dir(str(args.torch_cache_dir))

    class_names = discover_classes(args.dataset_dir)
    samples = build_samples(
        args.dataset_dir,
        class_names,
        max_samples_per_class=args.max_samples_per_class,
        seed=args.seed,
    )
    train_samples, validation_samples = split_samples(
        samples=samples,
        validation_size=args.validation_size,
        seed=args.seed,
    )

    train_transform, validation_transform = build_transforms()
    train_dataset = PlantVillageDataset(train_samples, transform=train_transform)
    validation_dataset = PlantVillageDataset(validation_samples, transform=validation_transform)

    train_loader = DataLoader(
        train_dataset,
        batch_size=args.batch_size,
        shuffle=True,
        num_workers=2,
    )
    validation_loader = DataLoader(
        validation_dataset,
        batch_size=args.batch_size,
        shuffle=False,
        num_workers=2,
    )

    device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
    model = build_model(
        num_classes=len(class_names),
        pretrained=args.pretrained,
        architecture=args.architecture,
    ).to(device)
    criterion = nn.CrossEntropyLoss()
    optimizer = torch.optim.AdamW(model.parameters(), lr=args.learning_rate)

    best_accuracy = 0.0
    best_state = None
    history: list[dict[str, float | int]] = []

    for epoch in range(1, args.epochs + 1):
        train_loss, train_accuracy = train_one_epoch(
            model=model,
            dataloader=train_loader,
            criterion=criterion,
            optimizer=optimizer,
            device=device,
        )
        validation_loss, validation_accuracy = evaluate(
            model=model,
            dataloader=validation_loader,
            criterion=criterion,
            device=device,
        )

        print(
            f'Epoch {epoch}/{args.epochs} '
            f'train_loss={train_loss:.4f} train_acc={train_accuracy:.4f} '
            f'val_loss={validation_loss:.4f} val_acc={validation_accuracy:.4f}'
        )
        history.append(
            {
                'epoch': epoch,
                'train_loss': train_loss,
                'train_accuracy': train_accuracy,
                'validation_loss': validation_loss,
                'validation_accuracy': validation_accuracy,
            }
        )

        if validation_accuracy > best_accuracy:
            best_accuracy = validation_accuracy
            best_state = model.state_dict()

    if best_state is not None:
        model.load_state_dict(best_state)

    save_artifacts(
        model=model,
        class_names=class_names,
        output_dir=args.output_dir,
        validation_accuracy=best_accuracy,
        history=history,
        architecture=args.architecture,
    )
    print(f'Saved model to {args.output_dir / "plant_disease_model.pth"}')
    print(f'Best validation accuracy: {best_accuracy:.4f}')


if __name__ == '__main__':
    main()
