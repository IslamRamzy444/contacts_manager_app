import 'dart:math';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/core/utils/clock.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/contacts_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/sync_queue_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/remote/contacts_remote_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/models/sync_operation.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/repos/sync_repo_contract.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: SyncRepoContract)
class SyncRepoImpl implements SyncRepoContract {
  /// A change that failed this many times (server errors) is marked failed and
  /// shown to the user instead of being retried forever.
  static const int maxAttempts = 5;

  /// Back-off after the n-th failure: 5s, 10s, 20s, 40s ... capped.
  static const Duration baseBackoff = Duration(seconds: 5);
  static const Duration maxBackoff = Duration(minutes: 5);

  /// Not being able to reach the server is not the change's fault, so it does
  /// not count as an attempt; the whole queue just waits a bit.
  static const Duration offlineRetryDelay = Duration(seconds: 15);

  final SyncQueueLocalDataSourceContract _queue;
  final ContactsLocalDataSourceContract _contacts;
  final ContactsRemoteDataSourceContract _remote;
  final Clock _clock;

  SyncRepoImpl(this._queue, this._contacts, this._remote, this._clock);

  /// Delay before the n-th retry (n >= 1).
  static Duration backoffFor(int attempts) {
    final milliseconds =
        baseBackoff.inMilliseconds * pow(2, max(attempts - 1, 0)).toInt();
    return Duration(
      milliseconds: min(milliseconds, maxBackoff.inMilliseconds),
    );
  }

  @override
  Future<Duration?> syncPendingChanges() async {
    final loaded = await _queue.getOperations();
    if (loaded case ErrorResponse<List<SyncOperation>>()) return null;
    final operations = (loaded as SuccessResponse<List<SyncOperation>>).data;

    final now = _clock.now();
    for (var index = 0; index < operations.length; index++) {
      final operation = operations[index];
      if (!operation.isDueAt(now)) continue;

      final response = await _remote.deleteContact(operation.contactId);
      final error = response is ErrorResponse<void> ? response.error : null;

      if (error == null || _isAlreadyGone(error)) {
        await _completeDeletion(operation);
      } else if (error is RemoteException && error.isNetworkError) {
        // The connection dropped mid-sync: keep everything that is left
        // pending (unchanged attempts) and try again later.
        await _deferFrom(operations, index, error.message);
        break;
      } else {
        await _recordFailure(operation, error.message);
      }
    }
    return _timeUntilNextAttempt();
  }

  @override
  Future<Duration?> retryFailedChanges() async {
    await _queue.resetFailedOperations();
    return syncPendingChanges();
  }

  @override
  Stream<SyncSummaryEntity> watchSyncSummary() {
    return _queue.watchOperations().map((operations) {
      return SyncSummaryEntity(
        pendingCount: operations.where((op) => op.isPending).length,
        failedCount: operations
            .where((op) => op.status == SyncOperationStatus.failed)
            .length,
      );
    });
  }

  /// Deleting something the server no longer has is a success.
  bool _isAlreadyGone(AppException error) {
    return error is RemoteException && error.statusCode == 404;
  }

  Future<void> _completeDeletion(SyncOperation operation) async {
    await _contacts.confirmDeletionSynced(operation.contactId);
    await _queue.removeOperation(operation.contactId);
  }

  Future<void> _deferFrom(
    List<SyncOperation> operations,
    int fromIndex,
    String reason,
  ) async {
    final retryAt = _clock.now().add(offlineRetryDelay);
    for (final operation in operations.skip(fromIndex)) {
      if (!operation.isPending) continue;
      await _queue.saveOperation(
        operation.copyWith(nextAttemptAt: retryAt, lastError: reason),
      );
    }
  }

  Future<void> _recordFailure(SyncOperation operation, String reason) async {
    final attempts = operation.attempts + 1;
    final gaveUp = attempts >= maxAttempts;
    await _queue.saveOperation(
      operation.copyWith(
        attempts: attempts,
        lastError: reason,
        status: gaveUp ? SyncOperationStatus.failed : null,
        nextAttemptAt: gaveUp ? null : _clock.now().add(backoffFor(attempts)),
        clearNextAttempt: gaveUp,
      ),
    );
  }

  Future<Duration?> _timeUntilNextAttempt() async {
    final loaded = await _queue.getOperations();
    if (loaded case ErrorResponse<List<SyncOperation>>()) return null;
    final pending = (loaded as SuccessResponse<List<SyncOperation>>).data
        .where((operation) => operation.isPending);
    if (pending.isEmpty) return null;

    final now = _clock.now();
    Duration? shortest;
    for (final operation in pending) {
      final next = operation.nextAttemptAt;
      final wait = next == null || !next.isAfter(now)
          ? Duration.zero
          : next.difference(now);
      if (shortest == null || wait < shortest) shortest = wait;
    }
    return shortest;
  }
}
