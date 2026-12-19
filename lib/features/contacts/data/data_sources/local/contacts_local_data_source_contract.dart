import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';

abstract class ContactsLocalDataSourceContract {
  /// Reads one page from the local database, ordered by id.
  ///
  /// A non-empty [query] filters by name / email. The returned `total` is the
  /// number of matches for a query, or the best known size of the full list
  /// when there is no query.
  Future<BaseResponse<GetContactsResponse>> getContacts({
    required int skip,
    required int limit,
    String query = '',
  });

  /// The saved contact with this id, or `null` (inside a success) when it has
  /// never been saved on this device.
  Future<BaseResponse<UserDto?>> getContactById(int id);

  /// Saves contacts received from the server and returns what is now stored
  /// for each of them, in the same order. A contact that has local changes
  /// waiting to be synced is never overwritten: its local version is returned.
  ///
  /// [total] is the server-side size of the full list; pass it only for
  /// non-search responses.
  Future<BaseResponse<List<UserDto>>> upsertRemoteContacts(
    List<UserDto> users, {
    int? total,
  });
}
