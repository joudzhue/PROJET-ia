from __future__ import annotations

import argparse
import json
from pathlib import Path

import torch
from torch import nn
from torchvision import models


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


def main() -> None:
    parser = argparse.ArgumentParser(description='Export FarmMind model to ONNX.')
    parser.add_argument('--model-path', type=Path, required=True)
    parser.add_argument('--class-names', type=Path, required=True)
    parser.add_argument('--output-path', type=Path, default=Path('farmmind_model.onnx'))
    parser.add_argument(
        '--architecture',
        default='efficientnet_b3',
        choices=('efficientnet_b3', 'efficientnet_b0', 'mobilenet_v3_small'),
    )
    parser.add_argument('--opset', type=int, default=17)
    args = parser.parse_args()

    class_names = json.loads(args.class_names.read_text(encoding='utf-8'))
    model = build_model(args.architecture, len(class_names))
    checkpoint = torch.load(args.model_path, map_location='cpu')
    model.load_state_dict(checkpoint.get('model_state_dict', checkpoint))
    model.eval()

    args.output_path.parent.mkdir(parents=True, exist_ok=True)
    dummy_input = torch.randn(1, 3, 224, 224)
    torch.onnx.export(
        model,
        dummy_input,
        args.output_path,
        export_params=True,
        opset_version=args.opset,
        do_constant_folding=True,
        input_names=['image'],
        output_names=['logits'],
        dynamic_axes={'image': {0: 'batch_size'}, 'logits': {0: 'batch_size'}},
    )
    print(f'ONNX model exported to {args.output_path}')


if __name__ == '__main__':
    main()
