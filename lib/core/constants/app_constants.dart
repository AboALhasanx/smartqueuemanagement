/// App-wide constants and Firestore schema documentation.
///
/// =============================================================================
/// FIRESTORE SCHEMA
/// =============================================================================
///
/// organizations/{orgId}
///   - name: String
///   - location: GeoPoint (lat, lng)
///   - serviceType: String
///   - avgServiceTime: int (minutes)
///   - isActive: bool
///
/// queues/{orgId}
///   - currentNumber: int
///   - lastIssued: int
///   - createdAt: Timestamp
///   - updatedAt: Timestamp
///
/// tickets/{ticketId}
///   - userId: String
///   - orgId: String
///   - ticketNumber: int
///   - status: String (waiting|present|served|cancelled)
///   - joinedAt: Timestamp
///   - servedAt: Timestamp (nullable)
///   - estimatedWait: int (minutes, nullable)
///
/// users/{userId}
///   - displayName: String
///   - email: String
///   - fcmToken: String (nullable)
///   - createdAt: Timestamp
///
/// =============================================================================

class AppConstants {
  AppConstants._();

  // ---------------------------------------------------------------------------
  // API
  // ---------------------------------------------------------------------------
  /// Base URL for the FastAPI backend.
  /// Change this to your deployed server URL in production.
  static const String apiBaseUrl = 'http://10.0.2.2:8000';

  /// Prediction endpoint – accepts JSON body with
  /// `{ waiting_count: int, avg_service_time: float }`.
  static const String predictWaitEndpoint = '/api/v1/predict-wait';

  // ---------------------------------------------------------------------------
  // Firestore collection names
  // ---------------------------------------------------------------------------
  static const String usersCollection = 'users';
  static const String organizationsCollection = 'organizations';
  static const String queuesCollection = 'queues';
  static const String ticketsCollection = 'tickets';

  // ---------------------------------------------------------------------------
  // Ticket statuses
  // ---------------------------------------------------------------------------
  static const String ticketStatusWaiting = 'waiting';
  static const String ticketStatusPresent = 'present';
  static const String ticketStatusServed = 'served';
  static const String ticketStatusCancelled = 'cancelled';
}
