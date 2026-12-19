import 'package:contacts_manager_app/features/contacts/data/models/user_dto.dart';
import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/api/api_client/contacts_api_client.dart';
import 'package:contacts_manager_app/features/contacts/api/data_sources/remote/contacts_remote_data_source_impl.dart';
import 'package:contacts_manager_app/features/contacts/data/models/get_contacts_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/contact_fixtures.dart';

class MockContactsApiClient extends Mock implements ContactsApiClient {}

void main() {
  late MockContactsApiClient apiClient;
  late ContactsRemoteDataSourceImpl dataSource;

  setUp(() {
    apiClient = MockContactsApiClient();
    dataSource = ContactsRemoteDataSourceImpl(apiClient);
  });

  DioException connectionError() => DioException(
    requestOptions: RequestOptions(path: 'users'),
    type: DioExceptionType.connectionError,
    message: 'no route to host',
  );

  group('getContacts', () {
    test('wraps the api response in a SuccessResponse', () async {
      final response = buildResponse(buildUserDtos(1, 2), total: 2);
      when(
        () => apiClient.getContacts(20, 0),
      ).thenAnswer((_) async => response);

      final result = await dataSource.getContacts(skip: 0, limit: 20);

      expect(result, isA<SuccessResponse<GetContactsResponse>>());
      expect((result as SuccessResponse<GetContactsResponse>).data, response);
    });

    test('maps a dropped connection to a network RemoteException', () async {
      when(
        () => apiClient.getContacts(20, 0),
      ).thenAnswer((_) async => throw connectionError());

      final result = await dataSource.getContacts(skip: 0, limit: 20);

      expect(result, isA<ErrorResponse<GetContactsResponse>>());
      final error = (result as ErrorResponse<GetContactsResponse>).error;
      expect(error, isA<RemoteException>());
      expect((error as RemoteException).isNetworkError, isTrue);
    });

    test('a bad server response is not flagged as a network error', () async {
      when(() => apiClient.getContacts(20, 0)).thenAnswer(
        (_) async => throw DioException(
          requestOptions: RequestOptions(path: 'users'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: 'users'),
            statusCode: 500,
          ),
        ),
      );

      final result = await dataSource.getContacts(skip: 0, limit: 20);

      final error =
          (result as ErrorResponse<GetContactsResponse>).error
              as RemoteException;
      expect(error.isNetworkError, isFalse);
      expect(error.message, contains('500'));
    });
  });

  group('searchContacts', () {
    test('passes query, limit and skip to the api', () async {
      final response = buildResponse(buildUserDtos(1, 1), total: 1);
      when(
        () => apiClient.searchContacts('ann', 20, 40),
      ).thenAnswer((_) async => response);

      final result = await dataSource.searchContacts(
        query: 'ann',
        skip: 40,
        limit: 20,
      );

      expect(result, isA<SuccessResponse<GetContactsResponse>>());
      verify(() => apiClient.searchContacts('ann', 20, 40)).called(1);
    });

    test('returns an ErrorResponse when the request fails', () async {
      when(
        () => apiClient.searchContacts('ann', 20, 0),
      ).thenAnswer((_) async => throw connectionError());

      final result = await dataSource.searchContacts(
        query: 'ann',
        skip: 0,
        limit: 20,
      );

      expect(result, isA<ErrorResponse<GetContactsResponse>>());
    });
  });

  group('getContactById', () {
    test('wraps the contact in a SuccessResponse', () async {
      final user = buildUserDto(3);
      when(() => apiClient.getContactById(3)).thenAnswer((_) async => user);

      final result = await dataSource.getContactById(3);

      expect(result, isA<SuccessResponse<UserDto>>());
      expect((result as SuccessResponse<UserDto>).data, user);
    });

    test('maps a failure to an ErrorResponse', () async {
      when(
        () => apiClient.getContactById(3),
      ).thenAnswer((_) async => throw connectionError());

      final result = await dataSource.getContactById(3);

      expect(result, isA<ErrorResponse<UserDto>>());
      final error = (result as ErrorResponse<UserDto>).error as RemoteException;
      expect(error.isNetworkError, isTrue);
    });
  });

  group('deleteContact', () {
    test('returns a SuccessResponse when the server accepts it', () async {
      when(() => apiClient.deleteContact(3)).thenAnswer((_) async {});

      final result = await dataSource.deleteContact(3);

      expect(result, isA<SuccessResponse<void>>());
    });

    test('keeps the HTTP status so a 404 can be told apart', () async {
      when(() => apiClient.deleteContact(3)).thenAnswer(
        (_) async => throw DioException(
          requestOptions: RequestOptions(path: 'users/3'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: 'users/3'),
            statusCode: 404,
          ),
        ),
      );

      final result = await dataSource.deleteContact(3);

      final error = (result as ErrorResponse<void>).error as RemoteException;
      expect(error.statusCode, 404);
      expect(error.isNetworkError, isFalse);
    });

    test('a dropped connection is a network error', () async {
      when(
        () => apiClient.deleteContact(3),
      ).thenAnswer((_) async => throw connectionError());

      final result = await dataSource.deleteContact(3);

      final error = (result as ErrorResponse<void>).error as RemoteException;
      expect(error.isNetworkError, isTrue);
    });
  });
}
