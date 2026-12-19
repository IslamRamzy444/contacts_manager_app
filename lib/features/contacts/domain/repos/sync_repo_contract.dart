import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';

abstract class SyncRepoContract {
  /// Sends every queued change whose time has come. Returns how long to wait
  /// before the next one is due, or null when nothing is waiting.
  Future<Duration?> syncPendingChanges();

  /// Gives up-on changes a fresh start, then syncs.
  Future<Duration?> retryFailedChanges();

  /// The current summary, then a new one after every change to the queue.
  Stream<SyncSummaryEntity> watchSyncSummary();
}
