import 'dart:async';

import 'package:contacts_manager_app/core/network/connectivity_service.dart';
import 'package:contacts_manager_app/core/sync/sync_coordinator.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/sync_pending_changes_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/watch_sync_summary_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class FakeConnectivityService implements ConnectivityService {
  final StreamController<bool> controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get onlineChanges => controller.stream;
}

class MockSyncPendingChangesUseCase extends Mock
    implements SyncPendingChangesUseCase {}

class MockWatchSyncSummaryUseCase extends Mock
    implements WatchSyncSummaryUseCase {}

void main() {
  late FakeConnectivityService connectivity;
  late StreamController<SyncSummaryEntity> summaries;
  late MockSyncPendingChangesUseCase syncUseCase;
  late SyncCoordinator coordinator;

  const settle = Duration(milliseconds: 30);

  setUp(() {
    connectivity = FakeConnectivityService();
    summaries = StreamController<SyncSummaryEntity>.broadcast();
    syncUseCase = MockSyncPendingChangesUseCase();
    final watch = MockWatchSyncSummaryUseCase();
    when(() => watch.call()).thenAnswer((_) => summaries.stream);
    when(() => syncUseCase.call()).thenAnswer((_) async => null);
    coordinator = SyncCoordinator(connectivity, syncUseCase, watch);
  });

  tearDown(() async {
    await coordinator.dispose();
    await summaries.close();
    await connectivity.controller.close();
  });

  test('changes left in the queue by a previous session are synced at start', () async {
    coordinator.start();

    summaries.add(const SyncSummaryEntity(pendingCount: 2));
    await Future<void>.delayed(settle);

    verify(() => syncUseCase.call()).called(1);
  });

  test('an empty queue at start does not sync', () async {
    coordinator.start();

    summaries.add(const SyncSummaryEntity());
    await Future<void>.delayed(settle);

    verifyNever(() => syncUseCase.call());
  });

  test('coming back online syncs, going offline does not', () async {
    coordinator.start();

    connectivity.controller.add(false);
    await Future<void>.delayed(settle);
    verifyNever(() => syncUseCase.call());

    connectivity.controller.add(true);
    await Future<void>.delayed(settle);
    verify(() => syncUseCase.call()).called(1);
  });

  test('a newly queued change triggers a sync, an unchanged queue does not', () async {
    coordinator.start();
    summaries.add(const SyncSummaryEntity());
    await Future<void>.delayed(settle);

    summaries.add(const SyncSummaryEntity(pendingCount: 1));
    await Future<void>.delayed(settle);
    verify(() => syncUseCase.call()).called(1);
    clearInteractions(syncUseCase);

    // The queue was updated by the sync itself (same size): no new run.
    summaries.add(const SyncSummaryEntity(pendingCount: 1));
    await Future<void>.delayed(settle);
    verifyNever(() => syncUseCase.call());
  });

  test('runs again when the delay returned by the sync has passed', () async {
    var calls = 0;
    when(() => syncUseCase.call()).thenAnswer((_) async {
      calls++;
      return calls == 1 ? const Duration(milliseconds: 40) : null;
    });
    coordinator.start();
    connectivity.controller.add(true);

    await Future<void>.delayed(const Duration(milliseconds: 150));

    expect(calls, 2);
  });

  test('requests made during a run are merged into one extra pass', () async {
    final firstRun = Completer<Duration?>();
    var calls = 0;
    when(() => syncUseCase.call()).thenAnswer((_) {
      calls++;
      return calls == 1 ? firstRun.future : Future<Duration?>.value(null);
    });

    final running = coordinator.sync();
    await coordinator.sync();
    await coordinator.sync();
    firstRun.complete(null);
    await running;

    expect(calls, 2);
  });
}
