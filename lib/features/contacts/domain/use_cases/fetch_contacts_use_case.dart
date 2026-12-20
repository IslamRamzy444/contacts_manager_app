import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/repos/contacts_repo_contract.dart';
import 'package:injectable/injectable.dart';

@injectable
class FetchContactsUseCase {
  final ContactsRepoContract _repo;

  FetchContactsUseCase(this._repo);

  Future<BaseResponse<GetContactsEntity>> call({
    required int skip,
    required int limit,
    String query = '',
  }) {
    return _repo.fetchContacts(skip: skip, limit: limit, query: query);
  }
}
