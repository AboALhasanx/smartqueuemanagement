"""
Firebase Admin SDK initialization for server-side operations.

Requires a Firebase service account JSON file. Set the
GOOGLE_APPLICATION_CREDENTIALS environment variable or place
the credential file at the path below.
"""

import os
import firebase_admin
from firebase_admin import credentials, firestore

_FIREBASE_APP = None
_DB = None


def get_firebase_app():
    """Return the singleton Firebase app instance, initialising it if needed."""
    global _FIREBASE_APP
    if _FIREBASE_APP is None:
        # Try to find credentials
        cred_path = os.environ.get(
            "GOOGLE_APPLICATION_CREDENTIALS",
            os.path.join(os.path.dirname(__file__), "..", "service-account.json"),
        )
        if os.path.exists(cred_path):
            cred = credentials.Certificate(cred_path)
            _FIREBASE_APP = firebase_admin.initialize_app(cred)
        else:
            # Fall back to application-default credentials (ADC)
            _FIREBASE_APP = firebase_admin.initialize_app()
    return _FIREBASE_APP


def get_db():
    """Return the Firestore client, reusing the initialised app."""
    global _DB
    if _DB is None:
        get_firebase_app()
        _DB = firestore.client()
    return _DB
