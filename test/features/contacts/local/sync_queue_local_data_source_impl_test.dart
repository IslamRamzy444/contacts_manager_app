import 'dart:io';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/sync_operation.dart';
import 'package:contacts_manager_app/features/contacts/local/data_sources/sync_queue_local_data_source_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late Box<String> box;
  late SyncQueueLocalDataSourceImpl dataSource;
  final t0 = DateTime(2026, 12, 19, 12);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('sync_queue_test');
    Hive.init(tempDir.path);
    box = await Hive.openBox<String>('sync_queue_test');
    dataSource = SyncQueueLocalDataSourceImpl(box);
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  Future<List<SyncOperation>> operations() async {
    final response = await dataSource.getOperations();
    return (response as SuccessResponse<List<SyncOperation>>).data;
  }

  test('a queued deletion starts pending with no attempts', () async {
    await dataSource.enqueueDelete(7, now: t0);

    final stored = (await operations()).single;

    expect(stored.contactId, 7);
    expect(stored.type, SyncOperationType.deleteContact);
    expect(stored.status, SyncOperationStatus.pending);
    expect(stored.attempts, 0);
    expect(stored.createdAt, t0);
    expect(stored.nextAttemptAt, isNull);
  });

  test('queueing the same deletion twice keeps one operation and its attempts', () async {
    await dataSource.enqueueDelete(7, now: t0);
    final withAttempts = (await operations()).single.copyWith(attempts: 3);
    await dataSource.saveOperation(withAttempts);

    await dataSource.enqueueDelete(7, now: t0.add(const Duration(minutes: 1)));

    final stored = await operations();
    expect(stored, hasLength(1));
    expect(stored.single.attempts, 3);
    expect(stored.single.createdAt, t0);
  });

  test('operations come back oldest first', () async {
    await dataSource.enqueueDelete(2, now: t0.add(const Duration(minutes: 5)));
    await dataSource.enqueueDelete(1, now: t0);

    expect((await operations()).map((o) => o.contactId), [1, 2]);
  });

  test('dates and error survive a save and reload', () async {
    await dataSource.enqueueDelete(7, now: t0);
    final changed = (await operations()).single.copyWith(
      attempts: 2,
      nextAttemptAt: t0.add(const Duration(seconds: 10)),
      lastError: 'Bad response (500)',
    );
    await dataSource.saveOperation(changed);

    final stored = (await operations()).single;

    expect(stored.attempts, 2);
    expect(stored.nextAttemptAt, t0.add(const Duration(seconds: 10)));
    expect(stored.lastError, 'Bad response (500)');
  });

  test('removing an operation empties the queue', () async {
    await dataSource.enqueueDelete(7, now: t0);

    await dataSource.removeOperation(7);

    expect(await operations(), isEmpty);
  });

  test('resetting gives failed operations a fresh start only', () async {
    await dataSource.enqueueDelete(1, now: t0);
    await dataSource.enqueueDelete(2, now: t0);
    final all = await operations();
    await dataSource.saveOperation(
      all.first.copyWith(
        status: SyncOperationStatus.failed,
        attempts: 5,
        lastError: 'boom',
      ),
    );
    await dataSource.saveOperation(all.last.copyWith(attempts: 2));

    await dataSource.resetFailedOperations();

    final byId = {for (final o in await operations()) o.contactId: o};
    expect(byId[1]!.status, SyncOperationStatus.pending);
    expect(byId[1]!.attempts, 0);
    expect(byId[1]!.lastError, isNull);
    expect(byId[2]!.attempts, 2);
  });

  test('a corrupt record is skipped', () async {
    await dataSource.enqueueDelete(1, now: t0);
    await box.put('99', 'garbage');

    expect((await operations()).map((o) => o.contactId), [1]);
  });

  test('watching emits the queue now and after every change', () async {
    final emitted = <List<SyncOperation>>[];
    final subscription = dataSource.watchOperations().listen(emitted.add);
    addTearDown(subscription.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(emitted.last, isEmpty);

    await dataSource.enqueueDelete(4, now: t0);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(emitted.last.map((o) => o.contactId), [4]);

    await dataSource.removeOperation(4);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(emitted.last, isEmpty);
  });

  test('isDueAt respects pending status and the back-off time', () {
    final op = SyncOperation(
      contactId: 1,
      type: SyncOperationType.deleteContact,
      createdAt: t0,
      nextAttemptAt: t0.add(const Duration(seconds: 10)),
    );

    expect(op.isDueAt(t0), isFalse);
    expect(op.isDueAt(t0.add(const Duration(seconds: 10))), isTrue);
    expect(
      op
          .copyWith(status: SyncOperationStatus.failed)
          .isDueAt(t0.add(const Duration(hours: 1))),
      isFalse,
    );
  });
}
