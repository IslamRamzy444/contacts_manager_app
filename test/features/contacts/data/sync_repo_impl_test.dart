import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/contacts_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/remote/contacts_remote_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/models/sync_operation.dart';
import 'package:contacts_manager_app/features/contacts/data/repos/sync_repo_impl.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fakes.dart';

class MockRemoteDataSource extends Mock
    implements ContactsRemoteDataSourceContract {}

class MockLocalDataSource extends Mock
    implements ContactsLocalDataSourceContract {}

void main() {
  late FakeSyncQueue queue;
  late FakeClock clock;
  late MockRemoteDataSource remote;
  late MockLocalDataSource local;
  late SyncRepoImpl repo;

  setUp(() {
    queue = FakeSyncQueue();
    clock = FakeClock();
    remote = MockRemoteDataSource();
    local = MockLocalDataSource();
    repo = SyncRepoImpl(queue, local, remote, clock);
    when(() => local.confirmDeletionSynced(any())).thenAnswer(
      (_) async => SuccessResponse<void>(data: null),
    );
  });

  void remoteReturns(int id, BaseResponse<void> response) {
    when(() => remote.deleteContact(id)).thenAnswer((_) async => response);
  }

  BaseResponse<void> ok() => SuccessResponse<void>(data: null);

  BaseResponse<void> failure(RemoteException error) =>
      ErrorResponse<void>(error: error);

  const offline = RemoteException(
    message: 'Connection error',
    isNetworkError: true,
  );
  const serverError = RemoteException(
    message: 'Bad response (500)',
    statusCode: 500,
  );
  const notFound = RemoteException(
    message: 'Bad response (404)',
    statusCode: 404,
  );

  Future<void> enqueue(int id) => queue.enqueueDelete(id, now: clock.now());

  test('a successful deletion is confirmed locally and leaves the queue', () async {
    await enqueue(1);
    remoteReturns(1, ok());

    final next = await repo.syncPendingChanges();

    expect(queue.operations, isEmpty);
    expect(next, isNull);
    verify(() => local.confirmDeletionSynced(1)).called(1);
  });

  test('a 404 means it is already gone and counts as success', () async {
    await enqueue(1);
    remoteReturns(1, failure(notFound));

    await repo.syncPendingChanges();

    expect(queue.operations, isEmpty);
    verify(() => local.confirmDeletionSynced(1)).called(1);
  });

  test('offline: nothing is lost, attempts do not grow, the queue waits', () async {
    await enqueue(1);
    await enqueue(2);
    remoteReturns(1, failure(offline));

    final next = await repo.syncPendingChanges();

    expect(queue.operations.keys, containsAll([1, 2]));
    for (final operation in queue.operations.values) {
      expect(operation.attempts, 0);
      expect(operation.status, SyncOperationStatus.pending);
      expect(
        operation.nextAttemptAt,
        clock.now().add(SyncRepoImpl.offlineRetryDelay),
      );
    }
    expect(next, SyncRepoImpl.offlineRetryDelay);
    // The second contact is not even tried once the first hit no connection.
    verifyNever(() => remote.deleteContact(2));
    verifyNever(() => local.confirmDeletionSynced(any()));
  });

  test('a connection that drops mid-sync keeps what already succeeded', () async {
    await enqueue(1);
    clock.advance(const Duration(seconds: 1));
    await enqueue(2);
    remoteReturns(1, ok());
    remoteReturns(2, failure(offline));

    await repo.syncPendingChanges();

    expect(queue.operations.keys, [2]);
    verify(() => local.confirmDeletionSynced(1)).called(1);
  });

  test('a server error is retried later with a growing delay', () async {
    await enqueue(1);
    remoteReturns(1, failure(serverError));

    final next = await repo.syncPendingChanges();

    final operation = queue.operations[1]!;
    expect(operation.attempts, 1);
    expect(operation.status, SyncOperationStatus.pending);
    expect(operation.lastError, 'Bad response (500)');
    expect(next, SyncRepoImpl.baseBackoff);

    clock.advance(SyncRepoImpl.baseBackoff);
    final nextAgain = await repo.syncPendingChanges();

    expect(queue.operations[1]!.attempts, 2);
    expect(nextAgain, SyncRepoImpl.baseBackoff * 2);
  });

  test('an operation that is not due yet is skipped', () async {
    await enqueue(1);
    remoteReturns(1, failure(serverError));
    await repo.syncPendingChanges();
    clearInteractions(remote);

    clock.advance(const Duration(seconds: 2));
    final next = await repo.syncPendingChanges();

    verifyNever(() => remote.deleteContact(any()));
    expect(next, const Duration(seconds: 3));
  });

  test('after the last allowed attempt it is marked failed and surfaced', () async {
    await enqueue(1);
    remoteReturns(1, failure(serverError));

    Duration? next;
    for (var i = 0; i < SyncRepoImpl.maxAttempts; i++) {
      next = await repo.syncPendingChanges();
      clock.advance(SyncRepoImpl.maxBackoff);
    }

    final operation = queue.operations[1]!;
    expect(operation.status, SyncOperationStatus.failed);
    expect(operation.attempts, SyncRepoImpl.maxAttempts);
    expect(operation.nextAttemptAt, isNull);
    expect(next, isNull);

    // Failed operations are not retried by themselves.
    clearInteractions(remote);
    await repo.syncPendingChanges();
    verifyNever(() => remote.deleteContact(any()));
  });

  test('retrying failed changes starts them over and sends them', () async {
    await enqueue(1);
    queue.operations[1] = queue.operations[1]!.copyWith(
      status: SyncOperationStatus.failed,
      attempts: SyncRepoImpl.maxAttempts,
    );
    remoteReturns(1, ok());

    await repo.retryFailedChanges();

    expect(queue.operations, isEmpty);
    verify(() => remote.deleteContact(1)).called(1);
  });

  test('back-off doubles and is capped', () {
    expect(SyncRepoImpl.backoffFor(1), const Duration(seconds: 5));
    expect(SyncRepoImpl.backoffFor(2), const Duration(seconds: 10));
    expect(SyncRepoImpl.backoffFor(3), const Duration(seconds: 20));
    expect(SyncRepoImpl.backoffFor(4), const Duration(seconds: 40));
    expect(SyncRepoImpl.backoffFor(30), SyncRepoImpl.maxBackoff);
  });

  test('the summary counts pending and failed changes', () async {
    await enqueue(1);
    await enqueue(2);
    queue.operations[2] = queue.operations[2]!.copyWith(
      status: SyncOperationStatus.failed,
    );

    final summary = await repo.watchSyncSummary().first;

    expect(summary.pendingCount, 1);
    expect(summary.failedCount, 1);
    expect(summary.hasFailures, isTrue);
    expect(const SyncSummaryEntity().hasFailures, isFalse);
  });
}
