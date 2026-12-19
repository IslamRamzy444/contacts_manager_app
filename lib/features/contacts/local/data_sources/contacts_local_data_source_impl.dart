import 'dart:math';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/core/constants/hive_boxes.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/contacts_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/features/contacts/local/models/contact_local_model.dart';
import 'package:contacts_manager_app/features/contacts/local/models/sync_status.dart';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

@Injectable(as: ContactsLocalDataSourceContract)
class ContactsLocalDataSourceImpl implements ContactsLocalDataSourceContract {
  static const String _totalKey = 'total';

  final Box<String> _contactsBox;
  final Box<String> _metaBox;

  ContactsLocalDataSourceImpl(
    @Named(HiveBoxes.contacts) this._contactsBox,
    @Named(HiveBoxes.contactsMeta) this._metaBox,
  );

  @override
  Future<BaseResponse<GetContactsResponse>> getContacts({
    required int skip,
    required int limit,
    String query = '',
  }) async {
    try {
      final normalizedQuery = _normalize(query);
      final all = _readAll();
      final matches = normalizedQuery.isEmpty
          ? all
          : all.where((user) => _matches(user, normalizedQuery)).toList();
      final page = matches.skip(skip).take(limit).toList();
      final total = normalizedQuery.isEmpty
          ? max(matches.length, _cachedTotal())
          : matches.length;
      return SuccessResponse<GetContactsResponse>(
        data: GetContactsResponse(
          users: page,
          total: total,
          skip: skip,
          limit: limit,
        ),
      );
    } catch (e) {
      return ErrorResponse<GetContactsResponse>(
        error: LocalException(message: 'Failed to read contacts: $e'),
      );
    }
  }

  @override
  Future<BaseResponse<UserDto?>> getContactById(int id) async {
    try {
      final model = _tryDecode(_contactsBox.get(id.toString()));
      return SuccessResponse<UserDto?>(data: model?.user);
    } catch (e) {
      return ErrorResponse<UserDto?>(
        error: LocalException(message: 'Failed to read contact: $e'),
      );
    }
  }

  @override
  Future<BaseResponse<List<UserDto>>> upsertRemoteContacts(
    List<UserDto> users, {
    int? total,
  }) async {
    try {
      final toWrite = <String, String>{};
      final stored = <UserDto>[];
      for (final user in users) {
        final id = user.id;
        if (id == null) {
          // Cannot be keyed, so it is shown but not persisted.
          stored.add(user);
          continue;
        }
        final existing = _tryDecode(_contactsBox.get(id.toString()));
        if (existing != null && existing.syncStatus != SyncStatus.synced) {
          // Local changes waiting for sync win over the server copy.
          stored.add(existing.user);
          continue;
        }
        toWrite[id.toString()] = ContactLocalModel(user: user).toJsonString();
        stored.add(user);
      }
      await _contactsBox.putAll(toWrite);
      if (total != null) {
        await _metaBox.put(_totalKey, total.toString());
      }
      return SuccessResponse<List<UserDto>>(data: stored);
    } catch (e) {
      return ErrorResponse<List<UserDto>>(
        error: LocalException(message: 'Failed to save contacts: $e'),
      );
    }
  }

  List<UserDto> _readAll() {
    final users = <UserDto>[];
    for (final raw in _contactsBox.values) {
      final model = _tryDecode(raw);
      if (model != null) users.add(model.user);
    }
    users.sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
    return users;
  }

  /// A corrupt record must not take the whole list down with it.
  ContactLocalModel? _tryDecode(String? raw) {
    if (raw == null) return null;
    try {
      return ContactLocalModel.fromJsonString(raw);
    } catch (_) {
      return null;
    }
  }

  int _cachedTotal() => int.tryParse(_metaBox.get(_totalKey) ?? '') ?? 0;

  String _normalize(String query) {
    return query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _matches(UserDto user, String normalizedQuery) {
    final fullName = '${user.firstName ?? ''} ${user.lastName ?? ''}'
        .toLowerCase();
    final email = (user.email ?? '').toLowerCase();
    return fullName.contains(normalizedQuery) ||
        email.contains(normalizedQuery);
  }
}
