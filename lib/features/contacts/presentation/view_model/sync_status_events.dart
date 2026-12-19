sealed class SyncStatusEvents {}

/// The user asked to try the failed changes again.
class RetrySyncEvent extends SyncStatusEvents {}
