"""
Linear Regression model for queue wait-time prediction.

Uses scikit-learn's LinearRegression trained on a minimal synthetic dataset.
The model predicts estimated wait time (minutes) given:
  - waiting_count: number of people currently in the queue
  - avg_service_time: average service time in minutes

In production, replace the synthetic data with historical ticket data
from Firestore and retrain periodically.
"""

import numpy as np
from sklearn.linear_model import LinearRegression


class QueuePredictionModel:
    """Simple linear regression model for wait-time prediction."""

    def __init__(self):
        self._model = LinearRegression()
        self._fitted = False
        self._train()

    def _train(self):
        """Train on synthetic data representative of a typical queue."""
        # Feature matrix: [waiting_count, avg_service_time]
        X = np.array([
            [1, 5],
            [2, 5],
            [3, 5],
            [5, 10],
            [10, 10],
            [15, 15],
            [20, 15],
            [30, 20],
            [50, 20],
            [100, 30],
        ], dtype=float)

        # Target: estimated_wait_minutes (roughly waiting_count * avg_service_time / 2)
        y = np.array([
            2.5, 5, 7.5, 25, 50, 112.5, 150, 300, 500, 1500,
        ], dtype=float)

        self._model.fit(X, y)
        self._fitted = True

    def predict(self, waiting_count: int, avg_service_time: float) -> float:
        """
        Predict estimated wait time in minutes.

        Parameters
        ----------
        waiting_count : int
            Number of people currently waiting in the queue.
        avg_service_time : float
            Average service time per person in minutes.

        Returns
        -------
        float
            Predicted wait time in minutes.
        """
        if not self._fitted:
            raise RuntimeError("Model has not been trained yet.")

        features = np.array([[waiting_count, avg_service_time]], dtype=float)
        prediction = self._model.predict(features)
        return float(max(prediction[0], 0.0))  # Clamp to non-negative

    @property
    def confidence(self) -> float:
        """
        Return the R² score as a crude confidence metric.
        Higher is better (max = 1.0).
        """
        if not self._fitted:
            return 0.0
        return float(self._model.score(
            self._model.feature_names_in_ if hasattr(self._model, "feature_names_in_") else None,
            self._model.predict(
                np.array([
                    [1, 5], [2, 5], [3, 5], [5, 10], [10, 10],
                    [15, 15], [20, 15], [30, 20], [50, 20], [100, 30],
                ])
            )
        ))


# Module-level singleton for reuse across requests
_prediction_model = None


def get_prediction_model() -> QueuePredictionModel:
    """Return the shared prediction model instance."""
    global _prediction_model
    if _prediction_model is None:
        _prediction_model = QueuePredictionModel()
    return _prediction_model
