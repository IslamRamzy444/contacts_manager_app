import 'dart:convert';
import 'package:contacts_manager_app/features/contacts/data/models/sync_operation.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/contact_input_entity.dart';
import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/core/utils/clock.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/contacts_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/sync_queue_local_data_source_contract.dart';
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
  final SyncQueueLocalDataSourceContract _syncQueue;
  final Clock _clock;

  ContactsRepoImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._syncQueue,
    this._clock,
  );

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

        final localPage = skip == 0 ? await _localDataSource.getContacts(skip: 0, limit: limit, query: query) : null;
        final created = localPage is SuccessResponse<GetContactsResponse> ? (localPage.data.users ?? []).where((u) => (u.id ?? 0) < 0).toList() : <UserDto>[];
        final page = GetContactsResponse(
          users: [...created, ...users],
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
    if (local case ErrorResponse<UserDto?>(:final error)
        when error is ContactDeletedException) {
      // Deleted by the user: never resurrect it from the server.
      return ErrorResponse<UserEntity>(error: error);
    }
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

  @override
  Future<BaseResponse<void>> deleteContact(int id) async {
    if (id < 0) {
      final removed = await _localDataSource.removeLocalContact(id);
      if (removed is ErrorResponse<void>) return removed;
      return _syncQueue.removeOperation(id);
    }
    // Queue first: if hiding the contact then fails, the queued operation is
    // removed again so a still-visible contact is never deleted remotely.
    final queued = await _syncQueue.enqueueDelete(id, now: _clock.now());
    if (queued case ErrorResponse<void>(:final error)) {
      return ErrorResponse<void>(error: error);
    }
    final hidden = await _localDataSource.markContactDeleted(id);
    if (hidden case ErrorResponse<void>(:final error)) {
      await _syncQueue.removeOperation(id);
      return ErrorResponse<void>(error: error);
    }
    return SuccessResponse<void>(data: null);
  }
  @override
  Future<BaseResponse<UserEntity>> createContact(ContactInputEntity input) async {
    final generated = await _localDataSource.generateLocalId();
    if (generated case ErrorResponse<int>(:final error)) return ErrorResponse<UserEntity>(error: error);
    final id = (generated as SuccessResponse<int>).data;
    final user = UserDto(id: id, firstName: input.firstName.trim(), lastName: input.lastName.trim(), email: input.email.trim(), phone: input.phone.trim());
    final saved = await _localDataSource.saveLocalContact(user);
    if (saved case ErrorResponse<void>(:final error)) return ErrorResponse<UserEntity>(error: error);
    final queued = await _syncQueue.saveOperation(SyncOperation(contactId: id, type: SyncOperationType.createContact, createdAt: _clock.now()));
    if (queued case ErrorResponse<void>(:final error)) { await _localDataSource.removeLocalContact(id); return ErrorResponse<UserEntity>(error: error); }
    return SuccessResponse<UserEntity>(data: user.toEntity());
  }
  @override
  Future<BaseResponse<UserEntity>> updateContact(int id, ContactInputEntity input) async {
    final loaded = await _localDataSource.getContactById(id);
    if (loaded case ErrorResponse<UserDto?>(:final error)) return ErrorResponse<UserEntity>(error: error);
    final old = (loaded as SuccessResponse<UserDto?>).data;
    if (old == null) return ErrorResponse<UserEntity>(error: const LocalException(message: 'Contact not found'));
    final user = UserDto.fromJson(jsonDecode(jsonEncode(old.toJson())) as Map<String, dynamic>)..firstName = input.firstName.trim()..lastName = input.lastName.trim()..email = input.email.trim()..phone = input.phone.trim();
    final saved = await _localDataSource.saveLocalContact(user);
    if (saved case ErrorResponse<void>(:final error)) return ErrorResponse<UserEntity>(error: error);
    final queued = await _syncQueue.saveOperation(SyncOperation(contactId: id, type: id < 0 ? SyncOperationType.createContact : SyncOperationType.updateContact, createdAt: _clock.now()));
    if (queued case ErrorResponse<void>(:final error)) { await _localDataSource.saveLocalContact(old); return ErrorResponse<UserEntity>(error: error); }
    return SuccessResponse<UserEntity>(data: user.toEntity());
  }

}
