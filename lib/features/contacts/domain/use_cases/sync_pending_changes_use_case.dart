import 'package:contacts_manager_app/features/contacts/domain/repos/sync_repo_contract.dart';
import 'package:injectable/injectable.dart';

@injectable
class SyncPendingChangesUseCase {
  final SyncRepoContract _repo;

  SyncPendingChangesUseCase(this._repo);

  /// Returns when to run again (null when nothing is waiting).
  Future<Duration?> call() => _repo.syncPendingChanges();
}
