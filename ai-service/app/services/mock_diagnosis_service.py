import hashlib

from fastapi import UploadFile

from app.models.diagnosis_response import DiagnosisResponse


class MockDiagnosisService:
    _diagnoses = (
        DiagnosisResponse(
            diseaseName='Mildiou de la tomate',
            confidence=87.5,
            description=(
                'Des taches irregulieres et un jaunissement des feuilles peuvent indiquer '
                'une infection fongique typique du mildiou.'
            ),
            treatment=(
                'Retirer les feuilles atteintes, ameliorer l aeration, eviter l arrosage '
                'sur le feuillage et appliquer un traitement fongicide adapte si necessaire.'
            ),
        ),
        DiagnosisResponse(
            diseaseName='Rouille du ble',
            confidence=82.3,
            description=(
                'La presence de petites pustules orange a brunes sur les feuilles peut '
                'correspondre a une attaque de rouille.'
            ),
            treatment=(
                'Surveiller la propagation, eliminer les residus contamines et appliquer '
                'un fongicide homologue si la pression de maladie augmente.'
            ),
        ),
        DiagnosisResponse(
            diseaseName='Oidium',
            confidence=79.8,
            description=(
                'Un depot poudreux blanchatre sur les feuilles est compatible avec une '
                'infection d oidium, favorisee par une mauvaise aeration.'
            ),
            treatment=(
                'Espacer les plants, reduire l humidite persistante et appliquer un '
                'traitement antifongique adapte a la culture.'
            ),
        ),
        DiagnosisResponse(
            diseaseName='Alternariose',
            confidence=84.1,
            description=(
                'Des taches brunes concentriques sur les feuilles peuvent signaler une '
                'alternariose, surtout en conditions chaudes et humides.'
            ),
            treatment=(
                'Supprimer les parties atteintes, eviter les projections d eau sur les '
                'feuilles et renforcer la rotation des cultures.'
            ),
        ),
        DiagnosisResponse(
            diseaseName='Stress hydrique',
            confidence=76.4,
            description=(
                'Un dessechement des bords foliaires et un affaissement general peuvent '
                'indiquer un stress hydrique plutot qu une maladie infectieuse.'
            ),
            treatment=(
                'Verifier l humidite du sol, ajuster l irrigation et ajouter un paillage '
                'pour limiter l evaporation.'
            ),
        ),
    )

    async def predict(self, image: UploadFile) -> DiagnosisResponse:
        image_bytes = await image.read()
        return self.predict_from_bytes(image_bytes=image_bytes, filename=image.filename)

    def predict_from_bytes(
        self,
        image_bytes: bytes,
        filename: str | None = None,
    ) -> DiagnosisResponse:
        fingerprint = self._fingerprint(image_bytes=image_bytes, filename=filename)
        diagnosis = self._diagnoses[fingerprint % len(self._diagnoses)]

        return DiagnosisResponse(
            diseaseName=diagnosis.diseaseName,
            confidence=self._confidence(diagnosis.confidence, fingerprint),
            description=diagnosis.description,
            treatment=diagnosis.treatment,
        )

    def _fingerprint(self, image_bytes: bytes, filename: str | None) -> int:
        hash_input = image_bytes + (filename or '').encode('utf-8')
        digest = hashlib.sha256(hash_input).hexdigest()
        return int(digest[:12], 16)

    def _confidence(self, base_confidence: float, fingerprint: int) -> float:
        variation = ((fingerprint // 17) % 90) / 10
        confidence = base_confidence - 4.5 + variation
        return round(max(70.0, min(confidence, 94.0)), 1)
