import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/address_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/company_entity.dart';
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
  late ContactDetailsViewModel viewModel;

  setUp(() {
    getContactById = MockGetContactByIdUseCase();
    viewModel = ContactDetailsViewModel(
      getContactById,
      MockDeleteContactUseCase(),
    );
  });

  tearDown(() => viewModel.close());

  Future<void> pumpAndLoad(WidgetTester tester, {double textScale = 1}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: BlocProvider<ContactDetailsViewModel>.value(
          value: viewModel,
          child: const ContactDetailsView(contactId: 1),
        ),
      ),
    );
    await viewModel.doIntent(LoadContactDetailsEvent(1));
    await tester.pumpAndSettle();
  }

  void stubContact(UserEntity user) {
    when(
      () => getContactById.call(1),
    ).thenAnswer((_) async => SuccessResponse<UserEntity>(data: user));
  }

  testWidgets('shows every section of a complete contact', (tester) async {
    stubContact(
      UserEntity(
        id: 1,
        firstName: 'Emily',
        lastName: 'Johnson',
        email: 'emily@x.com',
        phone: '+81 965-431-3024',
        age: 28,
        gender: 'female',
        birthDate: '1996-5-30',
        address: AddressEntity(
          address: '626 Main Street',
          city: 'Phoenix',
          state: 'Mississippi',
          postalCode: '29112',
          country: 'United States',
        ),
        company: CompanyEntity(
          name: 'Dooley, Kozey and Cronin',
          title: 'Sales Manager',
          department: 'Engineering',
        ),
      ),
    );

    await pumpAndLoad(tester);

    expect(find.text('Emily Johnson'), findsOneWidget);
    expect(find.text('Sales Manager · Dooley, Kozey and Cronin'), findsOneWidget);
    expect(find.text('emily@x.com'), findsOneWidget);
    expect(find.text('+81 965-431-3024'), findsOneWidget);
    expect(find.text('28'), findsOneWidget);
    expect(find.text('Phoenix'), findsOneWidget);
    expect(find.text('Engineering'), findsOneWidget);
    expect(find.text(UiConstants.contactSection), findsOneWidget);
    expect(find.text(UiConstants.personalSection), findsOneWidget);
  });

  testWidgets('leaves out missing fields and empty sections', (tester) async {
    stubContact(
      UserEntity(id: 1, firstName: 'Only', email: 'only@x.com', phone: '  '),
    );

    await pumpAndLoad(tester);

    expect(find.text('Only'), findsWidgets);
    expect(find.text('only@x.com'), findsOneWidget);
    expect(find.text(UiConstants.phoneLabel), findsNothing);
    expect(find.text(UiConstants.personalSection), findsNothing);
    expect(find.text(UiConstants.addressSection), findsNothing);
    expect(find.text(UiConstants.workSection), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the unnamed placeholder for a contact without a name', (
    tester,
  ) async {
    stubContact(UserEntity(id: 1));

    await pumpAndLoad(tester);

    expect(find.text(UiConstants.unnamedContact), findsOneWidget);
  });

  testWidgets('offline and never saved: no-connection state, retry works', (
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
    await pumpAndLoad(tester);
    expect(find.text(UiConstants.noConnectionTitle), findsOneWidget);

    stubContact(UserEntity(id: 1, firstName: 'Back', lastName: 'Online'));
    await tester.tap(find.text(UiConstants.retry));
    await tester.pumpAndSettle();

    expect(find.text(UiConstants.noConnectionTitle), findsNothing);
    expect(find.text('Back Online'), findsOneWidget);
  });

  testWidgets('long values and large text scroll instead of overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    stubContact(
      UserEntity(
        id: 1,
        firstName: 'Bartholomew-Maximilian-Alexander',
        lastName: 'Wolfeschlegelsteinhausenbergerdorff-李小龍',
        email: 'a.very.long.email.address.that.keeps.going@subdomain.example-company.com',
        address: AddressEntity(
          address: '12345 An Extremely Long Street Name That Goes On Boulevard',
        ),
      ),
    );

    await pumpAndLoad(tester, textScale: 2.0);

    expect(tester.takeException(), isNull);
  });
}
