import 'dart:async';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/delete_contact_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/get_contact_by_id_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_details_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetContactByIdUseCase extends Mock implements GetContactByIdUseCase {}

class MockDeleteContactUseCase extends Mock implements DeleteContactUseCase {}

void main() {
  late MockGetContactByIdUseCase getContactById;
  late MockDeleteContactUseCase deleteContact;
  late ContactDetailsViewModel viewModel;
  int? poppedWith;
  var popped = false;

  setUp(() {
    getContactById = MockGetContactByIdUseCase();
    deleteContact = MockDeleteContactUseCase();
    viewModel = ContactDetailsViewModel(getContactById, deleteContact);
    poppedWith = null;
    popped = false;
    when(() => getContactById.call(1)).thenAnswer(
      (_) async => SuccessResponse<UserEntity>(
        data: UserEntity(id: 1, firstName: 'Ann', lastName: 'Lee'),
      ),
    );
  });

  tearDown(() => viewModel.close());

  /// Opens the details page on top of a first page, like the router does, so
  /// the value it pops with can be observed.
  Future<void> openDetails(WidgetTester tester) async {
    // Loaded before the page opens: a spinner on screen would keep
    // pumpAndSettle waiting forever.
    await viewModel.doIntent(LoadContactDetailsEvent(1));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                poppedWith = await Navigator.of(context).push<int>(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider<ContactDetailsViewModel>.value(
                      value: viewModel,
                      child: const ContactDetailsView(contactId: 1),
                    ),
                  ),
                );
                popped = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the delete button asks for confirmation first', (tester) async {
    await openDetails(tester);

    await tester.tap(find.byTooltip(UiConstants.deleteContactTooltip));
    await tester.pumpAndSettle();

    expect(find.text(UiConstants.deleteDialogTitle), findsOneWidget);
    expect(find.text(UiConstants.deleteDialogMessage('Ann Lee')), findsOneWidget);
    verifyNever(() => deleteContact.call(any()));
  });

  testWidgets('cancelling keeps the contact and deletes nothing', (tester) async {
    await openDetails(tester);
    await tester.tap(find.byTooltip(UiConstants.deleteContactTooltip));
    await tester.pumpAndSettle();

    await tester.tap(find.text(UiConstants.cancel));
    await tester.pumpAndSettle();

    expect(find.text(UiConstants.deleteDialogTitle), findsNothing);
    expect(find.byType(ContactDetailsView), findsOneWidget);
    verifyNever(() => deleteContact.call(any()));
  });

  testWidgets('confirming deletes, leaves the page and hands back the id', (
    tester,
  ) async {
    when(() => deleteContact.call(1)).thenAnswer(
      (_) async => SuccessResponse<void>(data: null),
    );
    await openDetails(tester);
    await tester.tap(find.byTooltip(UiConstants.deleteContactTooltip));
    await tester.pumpAndSettle();

    await tester.tap(find.text(UiConstants.delete));
    await tester.pumpAndSettle();

    verify(() => deleteContact.call(1)).called(1);
    expect(find.byType(ContactDetailsView), findsNothing);
    expect(popped, isTrue);
    expect(poppedWith, 1);
  });

  testWidgets('a failed delete shows a message and stays on the page', (
    tester,
  ) async {
    when(() => deleteContact.call(1)).thenAnswer(
      (_) async => ErrorResponse<void>(
        error: const LocalException(message: 'disk full'),
      ),
    );
    await openDetails(tester);
    await tester.tap(find.byTooltip(UiConstants.deleteContactTooltip));
    await tester.pumpAndSettle();

    await tester.tap(find.text(UiConstants.delete));
    await tester.pumpAndSettle();

    expect(find.text(UiConstants.deleteFailed), findsOneWidget);
    expect(find.byType(ContactDetailsView), findsOneWidget);
    expect(popped, isFalse);
  });

  testWidgets('the delete button is not offered when the contact failed to load', (
    tester,
  ) async {
    when(() => getContactById.call(1)).thenAnswer(
      (_) async => ErrorResponse<UserEntity>(
        error: const RemoteException(
          message: 'Connection error',
          isNetworkError: true,
        ),
      ),
    );

    await openDetails(tester);

    expect(find.byTooltip(UiConstants.deleteContactTooltip), findsNothing);
  });
}
