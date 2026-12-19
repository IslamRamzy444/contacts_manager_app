import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/repos/contacts_repo_contract.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetContactByIdUseCase {
  final ContactsRepoContract _repo;

  GetContactByIdUseCase(this._repo);

  Future<BaseResponse<UserEntity>> call(int id) => _repo.getContactById(id);
}
