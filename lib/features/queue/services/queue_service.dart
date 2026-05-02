import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/ticket_model.dart';
import '../models/queue_model.dart';
import '../../../core/constants/app_constants.dart';

/// Service for queue and ticket operations on Firestore.
class QueueService {
  final FirebaseFirestore _firestore;
  final Uuid _uuid;

  QueueService({FirebaseFirestore? firestore, Uuid? uuid})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _uuid = uuid ?? const Uuid();

  // ---------------------------------------------------------------------------
  // Queue (per-organization)
  // ---------------------------------------------------------------------------

  /// Returns a real-time stream of the queue document for [orgId].
  Stream<QueueModel?> getQueueStream(String orgId) {
    return _firestore
        .collection(AppConstants.queuesCollection)
        .doc(orgId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) return null;
      return QueueModel.fromMap(orgId, snapshot.data()!);
    });
  }

  // ---------------------------------------------------------------------------
  // Tickets
  // ---------------------------------------------------------------------------

  /// Stream of tickets for [orgId], ordered by ticket number.
  Stream<List<TicketModel>> getTicketsStream(String orgId) {
    return _firestore
        .collection(AppConstants.ticketsCollection)
        .where('orgId', isEqualTo: orgId)
        .orderBy('ticketNumber', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TicketModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  /// Stream of a user's active (waiting) tickets.
  Stream<List<TicketModel>> getUserActiveTicketsStream(String userId) {
    return _firestore
        .collection(AppConstants.ticketsCollection)
        .where('userId', isEqualTo: userId)
        .where('status', whereIn: [
          AppConstants.ticketStatusWaiting,
          AppConstants.ticketStatusPresent,
        ])
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TicketModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  /// Issues a new ticket for a user in an organization.
  ///
  /// Atomically increments `lastIssued` in the queue and creates a ticket.
  Future<TicketModel> issueTicket({
    required String userId,
    required String orgId,
  }) async {
    final queueRef =
        _firestore.collection(AppConstants.queuesCollection).doc(orgId);
    final ticketId = _uuid.v4();

    // Atomically increment the lastIssued counter
    final result = await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(queueRef);
      final queue = snapshot.data() ?? {};
      final nextNumber = (queue['lastIssued'] as int? ?? 0) + 1;

      transaction.update(queueRef, {
        'lastIssued': nextNumber,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return nextNumber;
    });

    final now = DateTime.now();
    final ticket = TicketModel(
      id: ticketId,
      userId: userId,
      orgId: orgId,
      ticketNumber: result,
      status: AppConstants.ticketStatusWaiting,
      joinedAt: now,
    );

    await _firestore
        .collection(AppConstants.ticketsCollection)
        .doc(ticketId)
        .set(ticket.toMap());

    return ticket;
  }

  /// Updates a ticket's status (present / served / cancelled).
  Future<void> updateTicketStatus({
    required String ticketId,
    required String newStatus,
  }) async {
    final updates = <String, dynamic>{
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (newStatus == AppConstants.ticketStatusServed) {
      updates['servedAt'] = DateTime.now();
    }

    await _firestore
        .collection(AppConstants.ticketsCollection)
        .doc(ticketId)
        .update(updates);

    // If a ticket is served, advance the queue's currentNumber.
    // We derive orgId from the ticket doc.
    if (newStatus == AppConstants.ticketStatusServed) {
      final ticketDoc =
          await _firestore.collection(AppConstants.ticketsCollection).doc(ticketId).get();
      final orgId = ticketDoc.data()?['orgId'] as String?;
      if (orgId != null) {
        await _firestore
            .collection(AppConstants.queuesCollection)
            .doc(orgId)
            .update({
          'currentNumber': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }
  }

  /// Fetches a single ticket by ID.
  Future<TicketModel?> getTicketById(String ticketId) async {
    final doc =
        await _firestore.collection(AppConstants.ticketsCollection).doc(ticketId).get();
    if (!doc.exists || doc.data() == null) return null;
    return TicketModel.fromMap(doc.id, doc.data()!);
  }
}
