import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/contacts_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/remote/contacts_remote_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/repos/contacts_repo_contract.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: ContactsRepoContract)
class ContactsRepoImpl implements ContactsRepoContract {
  final ContactsRemoteDataSourceContract _remoteDataSource;
  final ContactsLocalDataSourceContract _localDataSource;

  ContactsRepoImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<BaseResponse<GetContactsEntity>> getLocalContacts({
    required int skip,
    required int limit,
    String query = '',
  }) async {
    final response = await _localDataSource.getContacts(
      skip: skip,
      limit: limit,
      query: query,
    );
    switch (response) {
      case SuccessResponse<GetContactsResponse>():
        final entity = response.data.toEntity()..isFromCache = true;
        return SuccessResponse<GetContactsEntity>(data: entity);
      case ErrorResponse<GetContactsResponse>():
        return ErrorResponse<GetContactsEntity>(error: response.error);
    }
  }

  @override
  Future<BaseResponse<GetContactsEntity>> fetchContacts({
    required int skip,
    required int limit,
    String query = '',
  }) async {
    final isSearch = query.trim().isNotEmpty;
    final remote = isSearch
        ? await _remoteDataSource.searchContacts(
            query: query.trim(),
            skip: skip,
            limit: limit,
          )
        : await _remoteDataSource.getContacts(skip: skip, limit: limit);

    switch (remote) {
      case ErrorResponse<GetContactsResponse>():
        return ErrorResponse<GetContactsEntity>(error: remote.error);
      case SuccessResponse<GetContactsResponse>():
        final response = remote.data;
        final remoteUsers = response.users ?? <UserDto>[];

        // The UI shows what the local database holds, so save first and hand
        // back the stored version (it keeps un-synced local edits intact).
        final saved = await _localDataSource.upsertRemoteContacts(
          remoteUsers,
          total: isSearch ? null : response.total,
        );
        // A failed local write must not hide data we already downloaded.
        final users = switch (saved) {
          SuccessResponse<List<UserDto>>(:final data) => data,
          ErrorResponse<List<UserDto>>() => remoteUsers,
        };

        final page = GetContactsResponse(
          users: users,
          total: response.total,
          skip: skip,
          limit: limit,
        );
        return SuccessResponse<GetContactsEntity>(data: page.toEntity());
    }
  }

  @override
  Future<BaseResponse<UserEntity>> getContactById(int id) async {
    final local = await _localDataSource.getContactById(id);
    if (local case SuccessResponse<UserDto?>(:final data)) {
      if (data != null) {
        return SuccessResponse<UserEntity>(data: data.toEntity());
      }
    }
    // Not saved on this device (or unreadable): ask the server.
    final remote = await _remoteDataSource.getContactById(id);
    switch (remote) {
      case ErrorResponse<UserDto>():
        return ErrorResponse<UserEntity>(error: remote.error);
      case SuccessResponse<UserDto>():
        final saved = await _localDataSource.upsertRemoteContacts([
          remote.data,
        ]);
        final user = switch (saved) {
          SuccessResponse<List<UserDto>>(:final data) when data.isNotEmpty =>
            data.first,
          _ => remote.data,
        };
        return SuccessResponse<UserEntity>(data: user.toEntity());
    }
  }
}
