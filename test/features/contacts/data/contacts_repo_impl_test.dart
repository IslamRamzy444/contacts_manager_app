import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/local/contacts_local_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/data_sources/remote/contacts_remote_data_source_contract.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/features/contacts/data/repos/contacts_repo_impl.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/contact_fixtures.dart';

class MockRemoteDataSource extends Mock
    implements ContactsRemoteDataSourceContract {}

class MockLocalDataSource extends Mock
    implements ContactsLocalDataSourceContract {}

void main() {
  late MockRemoteDataSource remote;
  late MockLocalDataSource local;
  late ContactsRepoImpl repo;

  const offlineError = RemoteException(
    message: 'Connection error',
    isNetworkError: true,
  );

  setUpAll(() => registerFallbackValue(<UserDto>[]));

  setUp(() {
    remote = MockRemoteDataSource();
    local = MockLocalDataSource();
    repo = ContactsRepoImpl(remote, local);
  });

  GetContactsEntity pageOf(BaseResponse<GetContactsEntity> response) {
    expect(response, isA<SuccessResponse<GetContactsEntity>>());
    return (response as SuccessResponse<GetContactsEntity>).data;
  }

  group('fetchContacts', () {
    test('saves the remote page locally and returns the stored users', () async {
      final remoteUsers = buildUserDtos(1, 2);
      // The local layer returns a version that differs from the server one
      // (e.g. an offline edit), and that is what must reach the UI.
      final storedUsers = [
        buildUserDto(1, firstName: 'Edited offline'),
        remoteUsers[1],
      ];
      when(() => remote.getContacts(skip: 0, limit: 20)).thenAnswer(
        (_) async => SuccessResponse<GetContactsResponse>(
          data: buildResponse(remoteUsers, total: 50),
        ),
      );
      when(() => local.upsertRemoteContacts(remoteUsers, total: 50)).thenAnswer(
        (_) async => SuccessResponse<List<UserDto>>(data: storedUsers),
      );

      final page = pageOf(await repo.fetchContacts(skip: 0, limit: 20));

      expect(page.users!.map((u) => u.firstName), ['Edited offline', 'First2']);
      expect(page.total, 50);
      expect(page.isFromCache, isFalse);
      verify(() => local.upsertRemoteContacts(remoteUsers, total: 50)).called(1);
    });

    test('uses the search endpoint and does not store a total for a query', () async {
      final remoteUsers = buildUserDtos(7, 1);
      when(
        () => remote.searchContacts(query: 'ann', skip: 0, limit: 20),
      ).thenAnswer(
        (_) async => SuccessResponse<GetContactsResponse>(
          data: buildResponse(remoteUsers, total: 1),
        ),
      );
      when(() => local.upsertRemoteContacts(remoteUsers, total: null)).thenAnswer(
        (_) async => SuccessResponse<List<UserDto>>(data: remoteUsers),
      );

      final page = pageOf(
        await repo.fetchContacts(skip: 0, limit: 20, query: ' ann '),
      );

      expect(page.users!.single.id, 7);
      verifyNever(() => remote.getContacts(skip: 0, limit: 20));
      verify(() => local.upsertRemoteContacts(remoteUsers, total: null)).called(1);
    });

    test('offline: returns the error and leaves the local data untouched', () async {
      when(() => remote.getContacts(skip: 0, limit: 20)).thenAnswer(
        (_) async => ErrorResponse<GetContactsResponse>(error: offlineError),
      );

      final response = await repo.fetchContacts(skip: 0, limit: 20);

      expect(response, isA<ErrorResponse<GetContactsEntity>>());
      final error = (response as ErrorResponse<GetContactsEntity>).error;
      expect((error as RemoteException).isNetworkError, isTrue);
      verifyZeroInteractions(local);
    });

    test('a failed local write still returns the downloaded contacts', () async {
      final remoteUsers = buildUserDtos(1, 2);
      when(() => remote.getContacts(skip: 0, limit: 20)).thenAnswer(
        (_) async => SuccessResponse<GetContactsResponse>(
          data: buildResponse(remoteUsers, total: 2),
        ),
      );
      when(() => local.upsertRemoteContacts(remoteUsers, total: 2)).thenAnswer(
        (_) async => ErrorResponse<List<UserDto>>(
          error: const LocalException(message: 'disk full'),
        ),
      );

      final page = pageOf(await repo.fetchContacts(skip: 0, limit: 20));

      expect(page.users!.map((u) => u.id), [1, 2]);
    });

    test('a response without a users list is treated as an empty page', () async {
      when(() => remote.getContacts(skip: 0, limit: 20)).thenAnswer(
        (_) async => SuccessResponse<GetContactsResponse>(
          data: GetContactsResponse(users: null, total: 0),
        ),
      );
      when(() => local.upsertRemoteContacts(<UserDto>[], total: 0)).thenAnswer(
        (_) async => SuccessResponse<List<UserDto>>(data: <UserDto>[]),
      );

      final page = pageOf(await repo.fetchContacts(skip: 0, limit: 20));

      expect(page.users, isEmpty);
    });
  });

  group('getLocalContacts', () {
    test('maps the stored page and flags it as coming from the cache', () async {
      when(
        () => local.getContacts(skip: 0, limit: 20, query: ''),
      ).thenAnswer(
        (_) async => SuccessResponse<GetContactsResponse>(
          data: buildResponse(buildUserDtos(1, 3), total: 208),
        ),
      );

      final page = pageOf(await repo.getLocalContacts(skip: 0, limit: 20));

      expect(page.users, hasLength(3));
      expect(page.total, 208);
      expect(page.isFromCache, isTrue);
      verifyZeroInteractions(remote);
    });

    test('forwards the search query to the local database', () async {
      when(
        () => local.getContacts(skip: 0, limit: 20, query: 'ann'),
      ).thenAnswer(
        (_) async => SuccessResponse<GetContactsResponse>(
          data: buildResponse(<UserDto>[], total: 0),
        ),
      );

      final page = pageOf(
        await repo.getLocalContacts(skip: 0, limit: 20, query: 'ann'),
      );

      expect(page.users, isEmpty);
      verify(() => local.getContacts(skip: 0, limit: 20, query: 'ann')).called(1);
    });

    test('propagates a local read failure', () async {
      when(() => local.getContacts(skip: 0, limit: 20, query: '')).thenAnswer(
        (_) async => ErrorResponse<GetContactsResponse>(
          error: const LocalException(message: 'corrupt'),
        ),
      );

      final response = await repo.getLocalContacts(skip: 0, limit: 20);

      expect(response, isA<ErrorResponse<GetContactsEntity>>());
    });
  });

  group('getContactById', () {
    test('a saved contact is returned without touching the network', () async {
      when(() => local.getContactById(1)).thenAnswer(
        (_) async => SuccessResponse<UserDto?>(data: buildUserDto(1)),
      );

      final response = await repo.getContactById(1);

      expect(response, isA<SuccessResponse<UserEntity>>());
      expect((response as SuccessResponse<UserEntity>).data.id, 1);
      verifyZeroInteractions(remote);
    });

    test('an unknown contact is fetched, saved and returned', () async {
      final fromServer = buildUserDto(9, firstName: 'Fetched');
      when(() => local.getContactById(9)).thenAnswer(
        (_) async => SuccessResponse<UserDto?>(data: null),
      );
      when(() => remote.getContactById(9)).thenAnswer(
        (_) async => SuccessResponse<UserDto>(data: fromServer),
      );
      when(() => local.upsertRemoteContacts([fromServer])).thenAnswer(
        (_) async => SuccessResponse<List<UserDto>>(data: [fromServer]),
      );

      final response = await repo.getContactById(9);

      expect((response as SuccessResponse<UserEntity>).data.firstName, 'Fetched');
      verify(() => local.upsertRemoteContacts([fromServer])).called(1);
    });

    test('unknown contact while offline returns the network error', () async {
      when(() => local.getContactById(9)).thenAnswer(
        (_) async => SuccessResponse<UserDto?>(data: null),
      );
      when(() => remote.getContactById(9)).thenAnswer(
        (_) async => ErrorResponse<UserDto>(error: offlineError),
      );

      final response = await repo.getContactById(9);

      expect(response, isA<ErrorResponse<UserEntity>>());
      verifyNever(() => local.upsertRemoteContacts(any()));
    });

    test('an unreadable local record falls back to the server', () async {
      final fromServer = buildUserDto(2);
      when(() => local.getContactById(2)).thenAnswer(
        (_) async => ErrorResponse<UserDto?>(
          error: const LocalException(message: 'corrupt'),
        ),
      );
      when(() => remote.getContactById(2)).thenAnswer(
        (_) async => SuccessResponse<UserDto>(data: fromServer),
      );
      when(() => local.upsertRemoteContacts([fromServer])).thenAnswer(
        (_) async => ErrorResponse<List<UserDto>>(
          error: const LocalException(message: 'disk full'),
        ),
      );

      final response = await repo.getContactById(2);

      // A failed save must not hide a contact we already downloaded.
      expect((response as SuccessResponse<UserEntity>).data.id, 2);
    });
  });
}
