import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/api_service.dart';

/// Aggregates data for the admin dashboard.
///
/// Combines Firestore queries with the FastAPI prediction endpoint.
class DashboardService {
  final FirebaseFirestore _firestore;
  final ApiService _apiService;

  DashboardService({
    FirebaseFirestore? firestore,
    ApiService? apiService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _apiService = apiService ?? ApiService();

  /// Returns the total number of active organizations.
  Future<int> getActiveOrganizationCount() async {
    final snapshot = await _firestore
        .collection(AppConstants.organizationsCollection)
        .where('isActive', isEqualTo: true)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  /// Returns today's ticket count for a given organization.
  Future<int> getTodayTicketCount(String orgId) async {
    final todayStart = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final snapshot = await _firestore
        .collection(AppConstants.ticketsCollection)
        .where('orgId', isEqualTo: orgId)
        .where('joinedAt', isGreaterThanOrEqualTo: todayStart)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  /// Returns the number of currently waiting tickets for an org.
  Future<int> getWaitingCount(String orgId) async {
    final snapshot = await _firestore
        .collection(AppConstants.ticketsCollection)
        .where('orgId', isEqualTo: orgId)
        .where('status', isEqualTo: AppConstants.ticketStatusWaiting)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  /// Calls the FastAPI prediction endpoint.
  ///
  /// Returns a map with `estimated_wait_minutes` and `confidence`.
  Future<Map<String, dynamic>> predictWaitTime({
    required int waitingCount,
    required double avgServiceTime,
  }) async {
    final response = await _apiService.post(
      AppConstants.predictWaitEndpoint,
      body: {
        'waiting_count': waitingCount,
        'avg_service_time': avgServiceTime,
      },
    );
    return response as Map<String, dynamic>;
  }
}
