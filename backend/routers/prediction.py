"""
Prediction router – exposes the wait-time estimation endpoint.
"""

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from models.queue_prediction_model import get_prediction_model

router = APIRouter(prefix="/api/v1", tags=["prediction"])


class PredictRequest(BaseModel):
    waiting_count: int = Field(..., ge=0, description="Number of people waiting")
    avg_service_time: float = Field(..., gt=0, description="Average service time in minutes")


class PredictResponse(BaseModel):
    estimated_wait_minutes: float
    confidence: float


@router.post("/predict-wait", response_model=PredictResponse)
def predict_wait(body: PredictRequest):
    """
    Predict the estimated wait time for a queue.

    Accepts the current waiting count and average service time,
    returns an estimated wait in minutes along with a confidence score.
    """
    try:
        model = get_prediction_model()
        estimated = model.predict(
            waiting_count=body.waiting_count,
            avg_service_time=body.avg_service_time,
        )
        confidence = model.confidence
        return PredictResponse(
            estimated_wait_minutes=round(estimated, 1),
            confidence=round(confidence, 4),
        )
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc))
