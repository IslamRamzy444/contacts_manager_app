import 'package:contacts_manager_app/features/contacts/domain/entities/contact_input_entity.dart';
import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';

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

  /// One contact. Read from the local database first; only a contact that was
  /// never saved on this device is fetched from the server (and then saved).
  Future<BaseResponse<UserEntity>> getContactById(int id);

  /// Optimistic delete: the contact disappears locally at once and the
  /// deletion is queued for the server. Succeeds even when offline.
  Future<BaseResponse<void>> deleteContact(int id);
  Future<BaseResponse<UserEntity>> createContact(ContactInputEntity input);
  Future<BaseResponse<UserEntity>> updateContact(int id, ContactInputEntity input);
}
