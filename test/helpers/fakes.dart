import 'dart:async';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/core/utils/clock.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/sync_queue_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/models/sync_operation.dart';

/// A clock the test moves by hand.
class FakeClock implements Clock {
  DateTime current;

  FakeClock([DateTime? start]) : current = start ?? DateTime(2026, 12, 19, 12);

  @override
  DateTime now() => current;

  void advance(Duration duration) => current = current.add(duration);
}

/// In-memory sync queue with the same rules as the Hive one (one operation per
/// contact), so sync logic can be tested without touching disk.
class FakeSyncQueue implements SyncQueueLocalDataSourceContract {
  final Map<int, SyncOperation> operations = {};
  final StreamController<List<SyncOperation>> _changes =
      StreamController<List<SyncOperation>>.broadcast();

  List<SyncOperation> get _sorted => operations.values.toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  void _notify() => _changes.add(_sorted);

  @override
  Future<BaseResponse<void>> enqueueDelete(
    int contactId, {
    required DateTime now,
  }) async {
    operations.putIfAbsent(
      contactId,
      () => SyncOperation(
        contactId: contactId,
        type: SyncOperationType.deleteContact,
        createdAt: now,
      ),
    );
    _notify();
    return SuccessResponse<void>(data: null);
  }

  @override
  Future<BaseResponse<List<SyncOperation>>> getOperations() async {
    return SuccessResponse<List<SyncOperation>>(data: _sorted);
  }

  @override
  Future<BaseResponse<void>> saveOperation(SyncOperation operation) async {
    operations[operation.contactId] = operation;
    _notify();
    return SuccessResponse<void>(data: null);
  }

  @override
  Future<BaseResponse<void>> removeOperation(int contactId) async {
    operations.remove(contactId);
    _notify();
    return SuccessResponse<void>(data: null);
  }

  @override
  Future<BaseResponse<void>> resetFailedOperations() async {
    for (final operation in operations.values.toList()) {
      if (operation.status == SyncOperationStatus.failed) {
        operations[operation.contactId] = operation.copyWith(
          status: SyncOperationStatus.pending,
          attempts: 0,
          clearNextAttempt: true,
          clearLastError: true,
        );
      }
    }
    _notify();
    return SuccessResponse<void>(data: null);
  }

  @override
  Stream<List<SyncOperation>> watchOperations() async* {
    yield _sorted;
    yield* _changes.stream;
  }
}
