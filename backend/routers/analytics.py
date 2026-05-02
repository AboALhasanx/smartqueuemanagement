"""
Analytics router – provides queue statistics from Firestore.
"""

from fastapi import APIRouter, HTTPException
from services.firebase_admin_service import get_db

router = APIRouter(prefix="/api/v1", tags=["analytics"])


@router.get("/analytics/organization/{org_id}/summary")
def get_organization_summary(org_id: str):
    """
    Return summary statistics for a given organisation.

    Returns:
        total_tickets_today: int
        currently_waiting: int
        avg_wait_time_minutes: float
    """
    try:
        db = get_db()
        now = firestore_timestamp_now()
        today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)

        # Tickets created today
        today_tickets = (
            db.collection("tickets")
            .where("orgId", "==", org_id)
            .where("joinedAt", ">=", today_start)
            .stream()
        )
        today_count = sum(1 for _ in today_tickets)

        # Currently waiting
        waiting_tickets = (
            db.collection("tickets")
            .where("orgId", "==", org_id)
            .where("status", "==", "waiting")
            .stream()
        )
        waiting_count = sum(1 for _ in waiting_tickets)

        return {
            "org_id": org_id,
            "total_tickets_today": today_count,
            "currently_waiting": waiting_count,
            "avg_wait_time_minutes": None,  # Computed client-side for now
        }
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc))


def firestore_timestamp_now():
    """Return a naive datetime matching Firestore's server timestamp."""
    from datetime import datetime, timezone
    return datetime.now(timezone.utc).replace(tzinfo=None)
