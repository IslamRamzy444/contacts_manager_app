import 'dart:convert';

enum SyncOperationType { deleteContact, createContact, updateContact }

enum SyncOperationStatus { pending, failed }

/// One queued change that still has to reach the server. There is at most one
/// operation per contact: a newer operation replaces the older one (e.g. a
/// delete replaces an unsynced edit of the same contact).
class SyncOperation {
  final int contactId;
  final SyncOperationType type;
  final SyncOperationStatus status;
  final int attempts;
  final DateTime createdAt;

  /// Earliest time the next attempt may run (back-off); null means "now".
  final DateTime? nextAttemptAt;
  final String? lastError;

  const SyncOperation({
    required this.contactId,
    required this.type,
    required this.createdAt,
    this.status = SyncOperationStatus.pending,
    this.attempts = 0,
    this.nextAttemptAt,
    this.lastError,
  });

  bool get isPending => status == SyncOperationStatus.pending;

  bool isDueAt(DateTime now) {
    final next = nextAttemptAt;
    return isPending && (next == null || !next.isAfter(now));
  }

  SyncOperation copyWith({
    SyncOperationStatus? status,
    int? attempts,
    DateTime? nextAttemptAt,
    bool clearNextAttempt = false,
    String? lastError,
    bool clearLastError = false,
  }) {
    return SyncOperation(
      contactId: contactId,
      type: type,
      createdAt: createdAt,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: clearNextAttempt
          ? null
          : (nextAttemptAt ?? this.nextAttemptAt),
      lastError: clearLastError ? null : (lastError ?? this.lastError),
    );
  }

  factory SyncOperation.fromJsonString(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    final next = map['nextAttemptAt'] as String?;
    return SyncOperation(
      contactId: map['contactId'] as int,
      type: SyncOperationType.values.byName(map['type'] as String),
      status: SyncOperationStatus.values.byName(map['status'] as String),
      attempts: map['attempts'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
      nextAttemptAt: next == null ? null : DateTime.parse(next),
      lastError: map['lastError'] as String?,
    );
  }

  String toJsonString() {
    return jsonEncode(<String, dynamic>{
      'contactId': contactId,
      'type': type.name,
      'status': status.name,
      'attempts': attempts,
      'createdAt': createdAt.toIso8601String(),
      'nextAttemptAt': nextAttemptAt?.toIso8601String(),
      'lastError': lastError,
    });
  }
}
