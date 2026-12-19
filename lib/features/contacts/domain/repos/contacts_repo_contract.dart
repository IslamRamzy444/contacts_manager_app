import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';

abstract class ContactsRepoContract {
  /// Reads a page from the local database only. Never touches the network.
  Future<BaseResponse<GetContactsEntity>> getLocalContacts({
    required int skip,
    required int limit,
    String query = '',
  });

  /// Fetches a page from the server (a search when [query] is not empty),
  /// saves it in the local database and returns what is now stored locally.
  Future<BaseResponse<GetContactsEntity>> fetchContacts({
    required int skip,
    required int limit,
    String query = '',
  });
}
