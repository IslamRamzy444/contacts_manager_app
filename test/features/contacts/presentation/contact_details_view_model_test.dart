import 'dart:async';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/delete_contact_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/get_contact_by_id_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/contact_fixtures.dart';

class MockGetContactByIdUseCase extends Mock implements GetContactByIdUseCase {}

class MockDeleteContactUseCase extends Mock implements DeleteContactUseCase {}

void main() {
  late MockGetContactByIdUseCase getContactById;
  late MockDeleteContactUseCase deleteContact;
  late ContactDetailsViewModel viewModel;

  setUp(() {
    getContactById = MockGetContactByIdUseCase();
    deleteContact = MockDeleteContactUseCase();
    viewModel = ContactDetailsViewModel(getContactById, deleteContact);
  });

  tearDown(() => viewModel.close());

  test('starts in the loading state', () {
    expect(viewModel.state.detailsState.isLoading, isTrue);
  });

  test('emits loading, then the contact', () async {
    final pending = Completer<BaseResponse<UserEntity>>();
    when(() => getContactById.call(4)).thenAnswer((_) => pending.future);

    final load = viewModel.doIntent(LoadContactDetailsEvent(4));
    expect(viewModel.state.detailsState.isLoading, isTrue);

    pending.complete(
      SuccessResponse<UserEntity>(data: buildUserEntity(4, firstName: 'Ann')),
    );
    await load;

    expect(viewModel.state.detailsState.isLoading, isFalse);
    expect(viewModel.state.detailsState.data?.firstName, 'Ann');
    expect(viewModel.state.detailsState.errorMessage, isNull);
  });

  test('offline for a never-saved contact: network error state', () async {
    when(() => getContactById.call(4)).thenAnswer(
      (_) async => ErrorResponse<UserEntity>(
        error: const RemoteException(
          message: 'Connection error',
          isNetworkError: true,
        ),
      ),
    );

    await viewModel.doIntent(LoadContactDetailsEvent(4));

    expect(viewModel.state.detailsState.data, isNull);
    expect(viewModel.state.detailsState.errorMessage, 'Connection error');
    expect(viewModel.state.isNetworkError, isTrue);
  });

  test('a server error is not flagged as a network error', () async {
    when(() => getContactById.call(4)).thenAnswer(
      (_) async => ErrorResponse<UserEntity>(
        error: const RemoteException(message: 'Bad response (404)'),
      ),
    );

    await viewModel.doIntent(LoadContactDetailsEvent(4));

    expect(viewModel.state.isNetworkError, isFalse);
    expect(viewModel.state.detailsState.errorMessage, isNotNull);
  });

  test('retrying after an error loads the contact', () async {
    when(() => getContactById.call(4)).thenAnswer(
      (_) async => ErrorResponse<UserEntity>(
        error: const RemoteException(message: 'x', isNetworkError: true),
      ),
    );
    await viewModel.doIntent(LoadContactDetailsEvent(4));

    when(() => getContactById.call(4)).thenAnswer(
      (_) async => SuccessResponse<UserEntity>(data: buildUserEntity(4)),
    );
    await viewModel.doIntent(LoadContactDetailsEvent(4));

    expect(viewModel.state.detailsState.data?.id, 4);
    expect(viewModel.state.isNetworkError, isFalse);
  });

  group('delete', () {
    Future<void> loadContact() async {
      when(() => getContactById.call(4)).thenAnswer(
        (_) async => SuccessResponse<UserEntity>(data: buildUserEntity(4)),
      );
      await viewModel.doIntent(LoadContactDetailsEvent(4));
    }

    test('marks the contact as deleted', () async {
      await loadContact();
      when(() => deleteContact.call(4)).thenAnswer(
        (_) async => SuccessResponse<void>(data: null),
      );

      await viewModel.doIntent(DeleteContactDetailsEvent());

      expect(viewModel.state.isDeleted, isTrue);
      expect(viewModel.state.isDeleting, isFalse);
      verify(() => deleteContact.call(4)).called(1);
    });

    test('a failure is reported once and the contact stays', () async {
      await loadContact();
      when(() => deleteContact.call(4)).thenAnswer(
        (_) async => ErrorResponse<void>(
          error: const LocalException(message: 'disk full'),
        ),
      );

      await viewModel.doIntent(DeleteContactDetailsEvent());

      expect(viewModel.state.isDeleted, isFalse);
      expect(viewModel.state.deleteFailureCount, 1);
      expect(viewModel.state.detailsState.data, isNotNull);
    });

    test('a double tap deletes only once', () async {
      await loadContact();
      final pending = Completer<BaseResponse<void>>();
      when(() => deleteContact.call(4)).thenAnswer((_) => pending.future);

      final first = viewModel.doIntent(DeleteContactDetailsEvent());
      final second = viewModel.doIntent(DeleteContactDetailsEvent());
      pending.complete(SuccessResponse<void>(data: null));
      await Future.wait([first, second]);

      verify(() => deleteContact.call(4)).called(1);
      expect(viewModel.state.isDeleted, isTrue);
    });

    test('does nothing when no contact is loaded', () async {
      await viewModel.doIntent(DeleteContactDetailsEvent());

      verifyNever(() => deleteContact.call(any()));
    });
  });
}
