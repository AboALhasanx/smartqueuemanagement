class TicketModel {
  final String id;
  final String userId;
  final String orgId;
  final int ticketNumber;
  final String status; // waiting | present | served | cancelled
  final DateTime joinedAt;
  final DateTime? servedAt;
  final int? estimatedWait; // minutes

  const TicketModel({
    required this.id,
    required this.userId,
    required this.orgId,
    required this.ticketNumber,
    required this.status,
    required this.joinedAt,
    this.servedAt,
    this.estimatedWait,
  });

  factory TicketModel.fromMap(String id, Map<String, dynamic> map) {
    return TicketModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      orgId: map['orgId'] as String? ?? '',
      ticketNumber: map['ticketNumber'] as int? ?? 0,
      status: map['status'] as String? ?? 'waiting',
      joinedAt: (map['joinedAt'] as dynamic)?.toDate() ?? DateTime.now(),
      servedAt: (map['servedAt'] as dynamic)?.toDate(),
      estimatedWait: map['estimatedWait'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'orgId': orgId,
      'ticketNumber': ticketNumber,
      'status': status,
      'joinedAt': joinedAt,
      'servedAt': servedAt,
      'estimatedWait': estimatedWait,
    };
  }

  bool get isWaiting => status == 'waiting';
  bool get isServed => status == 'served';
  bool get isCancelled => status == 'cancelled';
}
