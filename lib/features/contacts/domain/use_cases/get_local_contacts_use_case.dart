import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/repos/contacts_repo_contract.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetLocalContactsUseCase {
  final ContactsRepoContract _repo;

  GetLocalContactsUseCase(this._repo);

  Future<BaseResponse<GetContactsEntity>> call({
    required int skip,
    required int limit,
    String query = '',
  }) {
    return _repo.getLocalContacts(skip: skip, limit: limit, query: query);
  }
}
