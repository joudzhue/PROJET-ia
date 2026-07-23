# FarmMind AI - Entrainement PlantVillage Tomato

Ce dossier contient le pipeline d'entrainement Colab pour preparer un modele de diagnostic tomate FarmMind AI avec le dataset PlantVillage.

Le pipeline ne modifie pas le backend, le mobile, ni le service FastAPI de production. Il genere uniquement des artefacts d'entrainement a valider avant integration.

## Fichiers principaux

- `farmmind_training_colab.ipynb` : notebook Google Colab autonome.
- `dataset_utils.py` : utilitaires dataset hors notebook.
- `evaluate_model.py` : evaluation locale d'un checkpoint.
- `export_model.py` : export ONNX local.
- `requirements-training.txt` : dependances locales minimales.

## Dataset attendu

Le notebook cible PlantVillage avec les classes Tomato uniquement :

```text
Tomato___Bacterial_spot/
Tomato___Early_blight/
Tomato___Late_blight/
Tomato___Leaf_Mold/
Tomato___Septoria_leaf_spot/
Tomato___Spider_mites Two-spotted_spider_mite/
Tomato___Target_Spot/
Tomato___Tomato_Yellow_Leaf_Curl_Virus/
Tomato___Tomato_mosaic_virus/
Tomato___healthy/
```

Le notebook sait gerer deux formats :

```text
dataset/
  train/
    Tomato___healthy/
    Tomato___Late_blight/
  valid/
    Tomato___healthy/
    Tomato___Late_blight/
  test/
    Tomato___healthy/
```

ou :

```text
dataset/
  Tomato___healthy/
  Tomato___Late_blight/
  Tomato___Early_blight/
```

S'il n'y a pas de `train/valid/test`, le notebook cree automatiquement un split `70/15/15`.

## Lancement dans Google Colab

1. Ouvrir `farmmind_training_colab.ipynb` dans Google Colab.
2. Aller dans `Runtime > Change runtime type`.
3. Choisir `GPU`.
4. Placer le ZIP PlantVillage dans Google Drive, par exemple :

```text
MyDrive/FarmMind-AI/plantvillage.zip
```

5. Executer le notebook cellule par cellule.

Le notebook monte automatiquement Google Drive, cherche un ZIP contenant `plant` ou `tomato`, l'extrait si necessaire, puis filtre uniquement les classes `Tomato___...`.

## Variables importantes

Dans le notebook :

```python
ARCHITECTURE = 'efficientnet_b3'
```

Options :

- `efficientnet_b3` : valeur par defaut, meilleure capacite mais plus lourd.
- `efficientnet_b0` : plus leger, plus facile a integrer rapidement.

Si le ZIP n'est pas detecte automatiquement :

```python
DATASET_ZIP_PATH = '/content/drive/MyDrive/FarmMind-AI/plantvillage.zip'
```

Si le dataset est deja extrait :

```python
DATASET_ROOT_OVERRIDE = '/content/drive/MyDrive/FarmMind-AI/PlantVillage'
```

## Entrainement

Le notebook inclut :

- data augmentation avancee :
  - rotation ;
  - flip horizontal ;
  - zoom ;
  - brightness ;
  - contrast ;
  - random crop ;
- poids de classes pour gerer le desequilibre ;
- `EarlyStopping` ;
- `ReduceLROnPlateau` ;
- sauvegarde automatique du meilleur modele.

## Metriques generees

Le notebook calcule :

- accuracy ;
- precision ;
- recall ;
- F1-score ;
- matrice de confusion ;
- classification report.

## Artefacts generes

Dans Google Drive :

```text
MyDrive/FarmMind-AI/outputs/plantvillage_tomato/
```

Fichiers generes :

- `best_model.pth`
- `model.onnx`
- `class_names.json`
- `training_history.json`
- `classification_report.json`
- `classification_report.txt`
- `confusion_matrix.png`
- `training_curves.png`
- `sample_predictions.png`

## Test visuel automatique

La derniere cellule teste quelques images du dossier test et affiche :

- image ;
- maladie predite ;
- confiance ;
- vraie classe.

## Attention integration FastAPI

Le notebook utilise `EfficientNet-B3` par defaut.

Avant de remplacer un modele dans `ai-service/models/`, verifier que le loader de production supporte l'architecture choisie.

Pour une compatibilite plus simple avec un loader leger, lancer l'entrainement avec :

```python
ARCHITECTURE = 'efficientnet_b0'
```

## Evaluation locale optionnelle

```bash
python evaluate_model.py \
  --model-path outputs/plantvillage_tomato/best_model.pth \
  --class-names outputs/plantvillage_tomato/class_names.json \
  --test-dir dataset/test \
  --output-dir outputs/plantvillage_tomato/evaluation \
  --architecture efficientnet_b3
```

## Export ONNX local optionnel

```bash
python export_model.py \
  --model-path outputs/plantvillage_tomato/best_model.pth \
  --class-names outputs/plantvillage_tomato/class_names.json \
  --output-path outputs/plantvillage_tomato/model.onnx \
  --architecture efficientnet_b3
```

## Validation locale

La validation demandee pour ce dossier est uniquement syntaxique :

```bash
python -m py_compile dataset_utils.py evaluate_model.py export_model.py
python -c "import json; json.load(open('farmmind_training_colab.ipynb', encoding='utf-8'))"
```
