import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/retry_failed_sync_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/watch_sync_summary_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_view_model.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchSyncSummaryUseCase extends Mock
    implements WatchSyncSummaryUseCase {}

class MockRetryFailedSyncUseCase extends Mock
    implements RetryFailedSyncUseCase {}

/// A [SyncStatusViewModel] fed by [summaries] (nothing queued by default).
SyncStatusViewModel buildSyncStatusViewModel({
  Stream<SyncSummaryEntity>? summaries,
  RetryFailedSyncUseCase? retry,
}) {
  final watch = MockWatchSyncSummaryUseCase();
  when(
    () => watch.call(),
  ).thenAnswer((_) => summaries ?? const Stream<SyncSummaryEntity>.empty());
  final retryUseCase = retry ?? MockRetryFailedSyncUseCase();
  return SyncStatusViewModel(watch, retryUseCase);
}
