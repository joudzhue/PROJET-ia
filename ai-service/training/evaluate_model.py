from __future__ import annotations

import argparse
import json
from pathlib import Path

import matplotlib.pyplot as plt
import seaborn as sns
import torch
from sklearn.metrics import classification_report, confusion_matrix
from torch import nn
from torch.utils.data import DataLoader
from torchvision import datasets, models, transforms


def build_model(architecture: str, num_classes: int) -> nn.Module:
    if architecture == 'efficientnet_b3':
        model = models.efficientnet_b3(weights=None)
        model.classifier[1] = nn.Linear(model.classifier[1].in_features, num_classes)
        return model
    if architecture == 'efficientnet_b0':
        model = models.efficientnet_b0(weights=None)
        model.classifier[1] = nn.Linear(model.classifier[1].in_features, num_classes)
        return model
    if architecture == 'mobilenet_v3_small':
        model = models.mobilenet_v3_small(weights=None)
        model.classifier[3] = nn.Linear(model.classifier[3].in_features, num_classes)
        return model
    raise ValueError(f'Unsupported architecture: {architecture}')


@torch.no_grad()
def predict(model: nn.Module, dataloader: DataLoader, device: torch.device) -> tuple[list[int], list[int]]:
    model.eval()
    y_true: list[int] = []
    y_pred: list[int] = []
    for images, labels in dataloader:
        outputs = model(images.to(device))
        y_true.extend(labels.tolist())
        y_pred.extend(outputs.argmax(dim=1).cpu().tolist())
    return y_true, y_pred


def main() -> None:
    parser = argparse.ArgumentParser(description='Evaluate FarmMind trained model.')
    parser.add_argument('--model-path', type=Path, required=True)
    parser.add_argument('--class-names', type=Path, required=True)
    parser.add_argument('--test-dir', type=Path, required=True)
    parser.add_argument('--output-dir', type=Path, default=Path('reports'))
    parser.add_argument(
        '--architecture',
        default='efficientnet_b3',
        choices=('efficientnet_b3', 'efficientnet_b0', 'mobilenet_v3_small'),
    )
    parser.add_argument('--batch-size', type=int, default=32)
    args = parser.parse_args()

    class_names = json.loads(args.class_names.read_text(encoding='utf-8'))
    device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
    model = build_model(args.architecture, len(class_names)).to(device)
    checkpoint = torch.load(args.model_path, map_location=device)
    model.load_state_dict(checkpoint.get('model_state_dict', checkpoint))

    transform = transforms.Compose(
        [
            transforms.Resize((224, 224)),
            transforms.ToTensor(),
            transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
        ]
    )
    dataset = datasets.ImageFolder(args.test_dir, transform=transform)
    dataloader = DataLoader(dataset, batch_size=args.batch_size, shuffle=False, num_workers=2)
    y_true, y_pred = predict(model, dataloader, device)

    args.output_dir.mkdir(parents=True, exist_ok=True)
    report = classification_report(y_true, y_pred, target_names=class_names, output_dict=True, zero_division=0)
    (args.output_dir / 'classification_report.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    print(classification_report(y_true, y_pred, target_names=class_names, zero_division=0))

    matrix = confusion_matrix(y_true, y_pred)
    plt.figure(figsize=(max(8, len(class_names) * 0.8), max(6, len(class_names) * 0.7)))
    sns.heatmap(matrix, annot=True, fmt='d', cmap='Greens', xticklabels=class_names, yticklabels=class_names)
    plt.xlabel('Predicted')
    plt.ylabel('True')
    plt.tight_layout()
    plt.savefig(args.output_dir / 'confusion_matrix.png', dpi=180)


if __name__ == '__main__':
    main()
