class QueueModel {
  final String orgId;
  final int currentNumber;
  final int lastIssued;
  final DateTime createdAt;
  final DateTime updatedAt;

  const QueueModel({
    required this.orgId,
    required this.currentNumber,
    required this.lastIssued,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QueueModel.fromMap(String orgId, Map<String, dynamic> map) {
    return QueueModel(
      orgId: orgId,
      currentNumber: map['currentNumber'] as int? ?? 0,
      lastIssued: map['lastIssued'] as int? ?? 0,
      createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currentNumber': currentNumber,
      'lastIssued': lastIssued,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  /// Number of people currently waiting.
  int get waitingCount => lastIssued - currentNumber;
}
