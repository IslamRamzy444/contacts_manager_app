import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/api/api_client/contacts_api_client.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/remote/contacts_remote_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: ContactsRemoteDataSourceContract)
class ContactsRemoteDataSourceImpl implements ContactsRemoteDataSourceContract {
  final ContactsApiClient _apiClient;

  ContactsRemoteDataSourceImpl(this._apiClient);

  @override
  Future<BaseResponse<GetContactsResponse>> getContacts({
    required int skip,
    required int limit,
  }) async {
    try {
      final response = await _apiClient.getContacts(limit, skip);
      return SuccessResponse<GetContactsResponse>(data: response);
    } catch (e) {
      return ErrorResponse<GetContactsResponse>(
        error: RemoteException.fromDioError(e),
      );
    }
  }

  @override
  Future<BaseResponse<GetContactsResponse>> searchContacts({
    required String query,
    required int skip,
    required int limit,
  }) async {
    try {
      final response = await _apiClient.searchContacts(query, limit, skip);
      return SuccessResponse<GetContactsResponse>(data: response);
    } catch (e) {
      return ErrorResponse<GetContactsResponse>(
        error: RemoteException.fromDioError(e),
      );
    }
  }

  @override
  Future<BaseResponse<UserDto>> getContactById(int id) async {
    try {
      final response = await _apiClient.getContactById(id);
      return SuccessResponse<UserDto>(data: response);
    } catch (e) {
      return ErrorResponse<UserDto>(error: RemoteException.fromDioError(e));
    }
  }

  @override
  Future<BaseResponse<void>> deleteContact(int id) async {
    try {
      await _apiClient.deleteContact(id);
      return SuccessResponse<void>(data: null);
    } catch (e) {
      return ErrorResponse<void>(error: RemoteException.fromDioError(e));
    }
  }
  Map<String, dynamic> _body(UserDto u) => {'firstName': u.firstName, 'lastName': u.lastName, 'email': u.email, 'phone': u.phone};
  @override
  Future<BaseResponse<UserDto>> createContact(UserDto user) async {
    try { return SuccessResponse<UserDto>(data: await _apiClient.createContact(_body(user))); }
    catch (e) { return ErrorResponse<UserDto>(error: RemoteException.fromDioError(e)); }
  }
  @override
  Future<BaseResponse<UserDto>> updateContact(UserDto user) async {
    try { return SuccessResponse<UserDto>(data: await _apiClient.updateContact(user.id!, _body(user))); }
    catch (e) { return ErrorResponse<UserDto>(error: RemoteException.fromDioError(e)); }
  }
}
