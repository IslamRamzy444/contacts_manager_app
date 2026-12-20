import 'dart:io';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/features/contacts/local/data_sources/contacts_local_data_source_impl.dart';
import 'package:contacts_manager_app/features/contacts/local/models/contact_local_model.dart';
import 'package:contacts_manager_app/features/contacts/local/models/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../../../helpers/contact_fixtures.dart';

void main() {
  late Directory tempDir;
  late Box<String> contactsBox;
  late Box<String> metaBox;
  late ContactsLocalDataSourceImpl dataSource;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('contacts_hive_test');
    Hive.init(tempDir.path);
    contactsBox = await Hive.openBox<String>('contacts_test');
    metaBox = await Hive.openBox<String>('contacts_meta_test');
    dataSource = ContactsLocalDataSourceImpl(contactsBox, metaBox);
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  GetContactsResponse read(BaseResponse<GetContactsResponse> response) {
    expect(response, isA<SuccessResponse<GetContactsResponse>>());
    return (response as SuccessResponse<GetContactsResponse>).data;
  }

  test('an empty database returns an empty page, not an error', () async {
    final page = read(await dataSource.getContacts(skip: 0, limit: 20));

    expect(page.users, isEmpty);
    expect(page.total, 0);
  });

  test('saved contacts are returned ordered by id and can be paged', () async {
    // Saved out of order on purpose.
    await dataSource.upsertRemoteContacts([
      buildUserDto(3),
      buildUserDto(1),
      buildUserDto(2),
      buildUserDto(5),
      buildUserDto(4),
    ]);

    final firstPage = read(await dataSource.getContacts(skip: 0, limit: 2));
    final secondPage = read(await dataSource.getContacts(skip: 2, limit: 2));
    final lastPage = read(await dataSource.getContacts(skip: 4, limit: 2));

    expect(firstPage.users!.map((u) => u.id), [1, 2]);
    expect(secondPage.users!.map((u) => u.id), [3, 4]);
    expect(lastPage.users!.map((u) => u.id), [5]);
    expect(firstPage.total, 5);
  });

  test('the server total is remembered so hasMore works offline', () async {
    await dataSource.upsertRemoteContacts(buildUserDtos(1, 3), total: 208);

    final page = read(await dataSource.getContacts(skip: 0, limit: 20));

    expect(page.users, hasLength(3));
    expect(page.total, 208);
  });

  group('search', () {
    setUp(() async {
      await dataSource.upsertRemoteContacts([
        buildUserDto(1, firstName: 'Emily', lastName: 'Johnson'),
        buildUserDto(2, firstName: 'Michael', lastName: 'Williams'),
        buildUserDto(3, firstName: 'Sophia', lastName: 'Brown', email: 'emily.b@x.dev'),
      ], total: 208);
    });

    test('matches the name case-insensitively', () async {
      final page = read(
        await dataSource.getContacts(skip: 0, limit: 20, query: 'EMILY'),
      );

      expect(page.users!.map((u) => u.id), contains(1));
    });

    test('matches the full name across first and last name', () async {
      final page = read(
        await dataSource.getContacts(
          skip: 0,
          limit: 20,
          query: '  michael   williams ',
        ),
      );

      expect(page.users!.map((u) => u.id), [2]);
    });

    test('matches the email and reports the match count as total', () async {
      final page = read(
        await dataSource.getContacts(skip: 0, limit: 20, query: 'emily'),
      );

      // Emily Johnson (name) + Sophia Brown (email contains "emily").
      expect(page.users!.map((u) => u.id), [1, 3]);
      expect(page.total, 2);
    });

    test('returns an empty list when nothing matches', () async {
      final page = read(
        await dataSource.getContacts(skip: 0, limit: 20, query: 'zzz'),
      );

      expect(page.users, isEmpty);
      expect(page.total, 0);
    });
  });

  group('upsertRemoteContacts', () {
    test('overwrites a synced contact with the newer server copy', () async {
      await dataSource.upsertRemoteContacts([buildUserDto(1, firstName: 'Old')]);
      await dataSource.upsertRemoteContacts([buildUserDto(1, firstName: 'New')]);

      final page = read(await dataSource.getContacts(skip: 0, limit: 20));

      expect(page.users, hasLength(1));
      expect(page.users!.single.firstName, 'New');
    });

    test('never overwrites a contact with changes waiting to sync', () async {
      await contactsBox.put(
        '1',
        ContactLocalModel(
          user: buildUserDto(1, firstName: 'Edited offline'),
          syncStatus: SyncStatus.pending,
        ).toJsonString(),
      );

      final result = await dataSource.upsertRemoteContacts([
        buildUserDto(1, firstName: 'From server'),
      ]);

      final stored =
          (result as SuccessResponse<List<UserDto>>).data.single.firstName;
      final page = read(await dataSource.getContacts(skip: 0, limit: 20));
      expect(stored, 'Edited offline');
      expect(page.users!.single.firstName, 'Edited offline');
    });

    test('a corrupt record is skipped instead of breaking the list', () async {
      await dataSource.upsertRemoteContacts(buildUserDtos(1, 2));
      await contactsBox.put('99', 'this is not json');

      final page = read(await dataSource.getContacts(skip: 0, limit: 20));

      expect(page.users!.map((u) => u.id), [1, 2]);
    });
  });

  group('getContactById', () {
    test('returns the saved contact', () async {
      await dataSource.upsertRemoteContacts([
        buildUserDto(7, firstName: 'Saved'),
      ]);

      final response = await dataSource.getContactById(7);

      expect(response, isA<SuccessResponse<UserDto?>>());
      expect((response as SuccessResponse<UserDto?>).data?.firstName, 'Saved');
    });

    test('returns null (not an error) for a contact never saved', () async {
      final response = await dataSource.getContactById(404);

      expect(response, isA<SuccessResponse<UserDto?>>());
      expect((response as SuccessResponse<UserDto?>).data, isNull);
    });

    test('a corrupt record reads as "not saved"', () async {
      await contactsBox.put('5', 'not json');

      final response = await dataSource.getContactById(5);

      expect((response as SuccessResponse<UserDto?>).data, isNull);
    });
  });

  group('deleting', () {
    setUp(() async {
      await dataSource.upsertRemoteContacts(buildUserDtos(1, 5), total: 5);
    });

    test('a deleted contact disappears from the list and from lookups', () async {
      await dataSource.markContactDeleted(2);

      final page = read(await dataSource.getContacts(skip: 0, limit: 20));
      final byId = await dataSource.getContactById(2);

      expect(page.users!.map((u) => u.id), [1, 3, 4, 5]);
      expect(byId, isA<ErrorResponse<UserDto?>>());
      expect(
        (byId as ErrorResponse<UserDto?>).error,
        isA<ContactDeletedException>(),
      );
    });

    test('a refresh from the server does not bring it back', () async {
      await dataSource.markContactDeleted(2);

      final saved = await dataSource.upsertRemoteContacts(
        buildUserDtos(1, 5),
        total: 5,
      );

      final returned = (saved as SuccessResponse<List<UserDto>>).data;
      final page = read(await dataSource.getContacts(skip: 0, limit: 20));
      expect(returned.map((u) => u.id), [1, 3, 4, 5]);
      expect(page.users!.map((u) => u.id), [1, 3, 4, 5]);
    });

    test('positions still count the deleted contact (matches the server)', () async {
      await dataSource.markContactDeleted(2);

      final first = read(await dataSource.getContacts(skip: 0, limit: 2));
      final second = read(await dataSource.getContacts(skip: 2, limit: 2));

      // Window [1,2] minus deleted 2 -> [1]; window [3,4] -> [3,4].
      expect(first.users!.map((u) => u.id), [1]);
      expect(second.users!.map((u) => u.id), [3, 4]);
      expect(first.total, 5);
    });

    test('a deleted contact is also left out of search results', () async {
      await dataSource.markContactDeleted(2);

      final page = read(
        await dataSource.getContacts(skip: 0, limit: 20, query: 'first2'),
      );

      expect(page.users, isEmpty);
    });

    test('deleting twice is not an error', () async {
      await dataSource.markContactDeleted(2);

      final again = await dataSource.markContactDeleted(2);

      expect(again, isA<SuccessResponse<void>>());
    });

    test('deleting an unknown contact is an error', () async {
      final response = await dataSource.markContactDeleted(999);

      expect(response, isA<ErrorResponse<void>>());
    });

    test('confirming the sync keeps the tombstone but marks it synced', () async {
      await dataSource.markContactDeleted(2);
      final pending = ContactLocalModel.fromJsonString(contactsBox.get('2')!);
      expect(pending.syncStatus, SyncStatus.pending);

      await dataSource.confirmDeletionSynced(2);

      final confirmed = ContactLocalModel.fromJsonString(contactsBox.get('2')!);
      expect(confirmed.isDeleted, isTrue);
      expect(confirmed.syncStatus, SyncStatus.synced);
    });
  });
}
