import 'package:contacts_manager_app/features/contacts/domain/repos/sync_repo_contract.dart';
import 'package:injectable/injectable.dart';

@injectable
class RetryFailedSyncUseCase {
  final SyncRepoContract _repo;

  RetryFailedSyncUseCase(this._repo);

  Future<void> call() => _repo.retryFailedChanges();
}
