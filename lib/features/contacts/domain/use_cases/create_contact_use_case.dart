import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact_input_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/repos/contacts_repo_contract.dart';
import 'package:injectable/injectable.dart';
@injectable
class CreateContactUseCase {
 final ContactsRepoContract _repo;
 CreateContactUseCase(this._repo);
 Future<BaseResponse<UserEntity>> call(ContactInputEntity input) => _repo.createContact(input);
}
