from __future__ import annotations

import argparse
import json
from pathlib import Path
from urllib.parse import quote
from urllib.request import Request, urlopen


GITHUB_API_BASE = (
    'https://api.github.com/repos/spMohanty/PlantVillage-Dataset/contents/raw/color'
)

DEFAULT_CLASSES = (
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
)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description='Download a small Tomato PlantVillage dataset.')
    parser.add_argument(
        '--output-dir',
        type=Path,
        default=Path('dataset'),
        help='Output dataset directory.',
    )
    parser.add_argument(
        '--samples-per-class',
        type=int,
        default=40,
        help='Number of images to download per class.',
    )
    parser.add_argument(
        '--classes',
        nargs='*',
        default=list(DEFAULT_CLASSES),
        help='PlantVillage class folder names to download.',
    )
    return parser.parse_args()


def get_json(url: str) -> list[dict[str, object]]:
    request = Request(url, headers={'User-Agent': 'FarmMind-AI-dataset-downloader'})
    with urlopen(request, timeout=60) as response:
        return json.loads(response.read().decode('utf-8'))


def download_file(url: str, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    request = Request(url, headers={'User-Agent': 'FarmMind-AI-dataset-downloader'})
    with urlopen(request, timeout=120) as response:
        destination.write_bytes(response.read())


def download_class(class_name: str, output_dir: Path, samples_per_class: int) -> int:
    encoded_class_name = quote(class_name, safe='')
    class_api_url = f'{GITHUB_API_BASE}/{encoded_class_name}?ref=master'
    files = get_json(class_api_url)
    image_files = [
        file_info
        for file_info in files
        if file_info.get('type') == 'file' and str(file_info.get('name', '')).lower().endswith('.jpg')
    ]

    class_dir = output_dir / class_name
    downloaded = 0
    for file_info in image_files[:samples_per_class]:
        name = str(file_info['name'])
        download_url = str(file_info['download_url'])
        destination = class_dir / name
        if destination.exists():
            downloaded += 1
            continue

        download_file(download_url, destination)
        downloaded += 1

    return downloaded


def main() -> None:
    args = parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)

    summary: dict[str, int] = {}
    for class_name in args.classes:
        count = download_class(
            class_name=class_name,
            output_dir=args.output_dir,
            samples_per_class=args.samples_per_class,
        )
        summary[class_name] = count
        print(f'{class_name}: {count} images')

    summary_path = args.output_dir / 'download_summary.json'
    summary_path.write_text(json.dumps(summary, indent=2), encoding='utf-8')
    print(f'Summary written to {summary_path}')


if __name__ == '__main__':
    main()
