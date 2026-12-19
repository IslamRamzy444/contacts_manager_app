/// Tells the app when the device goes online or offline.
abstract class ConnectivityService {
  /// Emits `true` when a network interface comes up and `false` when the last
  /// one goes down. Having an interface does not guarantee internet access, so
  /// callers must still handle failing requests.
  Stream<bool> get onlineChanges;
}
