"""
Smart Queue Management – FastAPI Backend

Provides:
  - Health check
  - Wait-time prediction via Linear Regression
  - Analytics endpoints
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from routers import prediction, analytics

app = FastAPI(
    title="Smart Queue Management API",
    description="Backend AI layer for the Smart Queue Management application.",
    version="1.0.0",
)

# ---------------------------------------------------------------------------
# CORS – allow all origins for development
# ---------------------------------------------------------------------------
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ---------------------------------------------------------------------------
# Include routers
# ---------------------------------------------------------------------------
app.include_router(prediction.router)
app.include_router(analytics.router)


# ---------------------------------------------------------------------------
# Health check
# ---------------------------------------------------------------------------
@app.get("/health")
def health():
    """Return service health status."""
    return {"status": "ok"}
