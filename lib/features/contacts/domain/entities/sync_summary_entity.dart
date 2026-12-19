/// How many queued changes are waiting for the server, and how many gave up.
class SyncSummaryEntity {
  final int pendingCount;
  final int failedCount;

  const SyncSummaryEntity({this.pendingCount = 0, this.failedCount = 0});

  bool get hasFailures => failedCount > 0;
}
