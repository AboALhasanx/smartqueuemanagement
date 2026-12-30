# Smart Queue Management

**A queue you join by scanning a QR code — and a backend that tells you how long you will actually wait.**

Flutter client plus a small FastAPI prediction service. Organisations publish a queue, customers scan its QR code to take a ticket, and the backend estimates the wait from the current queue length and the average service time.

---

## What it does

- **Join by QR** — the customer scans an organisation's code, gets a ticket, and never installs anything else.
- **Live queue state** — Firebase Auth for identity, Firestore for the queue itself, FCM for "your turn is close" notifications.
- **Staff dashboard** — call the next ticket, watch the queue drain, see a per-organisation summary.
- **Wait-time prediction** — `POST /api/v1/predict-wait` returns an estimate plus the model's in-sample R² fit score. This score is not a calibrated measure of prediction uncertainty.

## Architecture

```
Flutter app  (lib/)
├── core/        theme · constants · services · utils
├── features/    auth · dashboard · organizations · queue · notifications
└── shared/      models · widgets
        │   Firebase Auth · Firestore · Cloud Messaging
        ▼
FastAPI service  (backend/)
├── routers/     prediction · analytics
├── models/      QueuePredictionModel  (scikit-learn LinearRegression)
└── services/    firebase_admin_service
```

## API

| Method | Path | Purpose |
|:--|:--|:--|
| `GET` | `/health` | Liveness check |
| `POST` | `/api/v1/predict-wait` | Wait estimate from `waiting_count` + `avg_service_time` |
| `GET` | `/api/v1/analytics/organization/{org_id}/summary` | Queue summary for one organisation |

## The honest part

The regression model is trained on a **small synthetic dataset** that mimics a typical queue. It is a working baseline and a clean seam for real data, not a tuned predictor — swap `_train()` for historical tickets and the rest of the pipeline stays the same. The API's `confidence` field is the in-sample R² fit score; it is not calibrated prediction uncertainty.

## Running it

**Backend**

```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --reload      # run from backend/: the imports are local
```

**App**

```bash
flutter pub get
flutter run
```

Firebase configuration is intentionally not committed: drop in your own `google-services.json` / `GoogleService-Info.plist`, and a service-account key for `firebase-admin` on the backend.

## Status

Course project, kept public because the split — a thin Flutter client over a Python prediction service — is the part worth reading. `flutter_template/` at the repository root is leftover scaffold and can be ignored.
