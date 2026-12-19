/// Where a locally stored contact stands relative to the server.
/// Contacts fetched from the API are always [synced]; the other values are
/// used by the create / edit / delete + sync-queue features.
enum SyncStatus {
  synced,
  pending,
  failed;

  static SyncStatus fromName(String? name) {
    return SyncStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => SyncStatus.synced,
    );
  }
}
