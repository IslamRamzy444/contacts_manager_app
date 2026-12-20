import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';

abstract class ContactsRemoteDataSourceContract {
  Future<BaseResponse<GetContactsResponse>> getContacts({
    required int skip,
    required int limit,
  });

  Future<BaseResponse<GetContactsResponse>> searchContacts({
    required String query,
    required int skip,
    required int limit,
  });

  Future<BaseResponse<UserDto>> getContactById(int id);

  Future<BaseResponse<void>> deleteContact(int id);
  Future<BaseResponse<UserDto>> createContact(UserDto user);
  Future<BaseResponse<UserDto>> updateContact(UserDto user);
}
