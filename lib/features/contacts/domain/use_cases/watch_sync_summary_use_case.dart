import 'package:contacts_manager_app/features/contacts/domain/entities/sync_summary_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/repos/sync_repo_contract.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchSyncSummaryUseCase {
  final SyncRepoContract _repo;

  WatchSyncSummaryUseCase(this._repo);

  Stream<SyncSummaryEntity> call() => _repo.watchSyncSummary();
}
