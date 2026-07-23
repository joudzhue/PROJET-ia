from pydantic import BaseModel, Field


class DiagnosisResponse(BaseModel):
    diseaseName: str = Field(..., examples=['Mildiou de la tomate'])
    confidence: float = Field(..., ge=0.0, le=100.0, examples=[87.5])
    probabilities: dict[str, float] = Field(default_factory=dict)
    description: str
    treatment: str
