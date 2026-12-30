import math
import unittest

from models.queue_prediction_model import QueuePredictionModel


class QueuePredictionModelTests(unittest.TestCase):
    def setUp(self):
        self.model = QueuePredictionModel()

    def test_predict_returns_non_negative_estimate(self):
        estimate = self.model.predict(waiting_count=3, avg_service_time=5)

        self.assertTrue(math.isfinite(estimate))
        self.assertGreaterEqual(estimate, 0)

    def test_confidence_returns_finite_training_fit_score(self):
        score = self.model.confidence

        self.assertTrue(math.isfinite(score))
        self.assertGreaterEqual(score, 0)
        self.assertLessEqual(score, 1)


if __name__ == "__main__":
    unittest.main()
