import 'dart:async';

import 'package:contacts_manager_app/core/network/connectivity_service.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/sync_pending_changes_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/watch_sync_summary_use_case.dart';
import 'package:injectable/injectable.dart';

/// Decides *when* queued changes are sent: on app start, when the device comes
/// back online, when a new change is queued, and when a back-off delay ends.
/// What is sent, and how failures are handled, lives in the sync repository.
@singleton
class SyncCoordinator {
  final ConnectivityService _connectivity;
  final SyncPendingChangesUseCase _syncPendingChanges;
  final WatchSyncSummaryUseCase _watchSyncSummary;

  SyncCoordinator(
    this._connectivity,
    this._syncPendingChanges,
    this._watchSyncSummary,
  );

  StreamSubscription<bool>? _connectivitySubscription;
  StreamSubscription<SyncSummaryEntity>? _summarySubscription;
  Timer? _retryTimer;
  bool _isSyncing = false;
  bool _syncRequestedWhileRunning = false;
  int _knownPendingCount = 0;

  void start() {
    _connectivitySubscription ??= _connectivity.onlineChanges.listen((online) {
      if (online) unawaited(sync());
    });
    // The first event carries what was queued in a previous session, later
    // ones fire when the queue grows (a new change, or a retry of failed ones).
    _summarySubscription ??= _watchSyncSummary.call().listen((summary) {
      final grew = summary.pendingCount > _knownPendingCount;
      _knownPendingCount = summary.pendingCount;
      if (grew || (summary.pendingCount > 0 && !_isSyncing && _retryTimer == null)) unawaited(sync());
    });
  }

  /// Runs one sync pass; calls made while one is running are merged into a
  /// single extra pass afterwards.
  Future<void> sync() async {
    if (_isSyncing) {
      _syncRequestedWhileRunning = true;
      return;
    }
    _isSyncing = true;
    _retryTimer?.cancel();
    Duration? retryIn;
    try {
      do {
        _syncRequestedWhileRunning = false;
        retryIn = await _syncPendingChanges.call();
      } while (_syncRequestedWhileRunning);
    } finally {
      _isSyncing = false;
    }
    if (retryIn != null) {
      _retryTimer = Timer(retryIn, () => unawaited(sync()));
    }
  }

  Future<void> dispose() async {
    _retryTimer?.cancel();
    await _connectivitySubscription?.cancel();
    await _summarySubscription?.cancel();
    _connectivitySubscription = null;
    _summarySubscription = null;
  }
}
