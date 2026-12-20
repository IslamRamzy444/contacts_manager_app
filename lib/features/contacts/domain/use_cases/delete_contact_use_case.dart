import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/domain/repos/contacts_repo_contract.dart';
import 'package:injectable/injectable.dart';

@injectable
class DeleteContactUseCase {
  final ContactsRepoContract _repo;

  DeleteContactUseCase(this._repo);

  Future<BaseResponse<void>> call(int id) => _repo.deleteContact(id);
}
