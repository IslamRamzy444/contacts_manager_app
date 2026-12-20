import 'dart:async';

import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/retry_failed_sync_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/watch_sync_summary_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Keeps the screen informed about changes waiting for the server (and those
/// that gave up), so they are never silently lost.
@injectable
class SyncStatusViewModel extends Cubit<SyncStatusStates> {
  final RetryFailedSyncUseCase _retryFailedSyncUseCase;
  StreamSubscription<SyncSummaryEntity>? _subscription;

  SyncStatusViewModel(
    WatchSyncSummaryUseCase watchSyncSummaryUseCase,
    this._retryFailedSyncUseCase,
  ) : super(const SyncStatusStates()) {
    _subscription = watchSyncSummaryUseCase.call().listen((summary) {
      emit(
        SyncStatusStates(
          pendingCount: summary.pendingCount,
          failedCount: summary.failedCount,
        ),
      );
    });
  }

  Future<void> doIntent(SyncStatusEvents event) async {
    switch (event) {
      case RetrySyncEvent():
        await _retryFailedSyncUseCase.call();
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
