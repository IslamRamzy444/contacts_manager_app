import 'package:hive/hive.dart';
import 'package:contacts_manager_app/core/providers/theme_view_model.dart';
import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:contacts_manager_app/core/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/fetch_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/get_local_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_view_model.dart';
import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/contact_fixtures.dart';
import '../../../helpers/sync_status_test_helpers.dart';

class MockGetLocalContactsUseCase extends Mock
    implements GetLocalContactsUseCase {}

class MockFetchContactsUseCase extends Mock implements FetchContactsUseCase {}

class MockThemeSettings extends Mock implements Box<String> {}

void main() {
  late ContactsViewModel viewModel;
  late SyncStatusViewModel syncViewModel;

  /// Contacts list at `/contacts`; its details route shows a button that
  /// pops back with [popResult] (what the real details screen does after a
  /// delete, or null for a plain back).
  Future<void> pumpApp(WidgetTester tester, {int? popResult}) async {
    final getLocal = MockGetLocalContactsUseCase();
    final fetch = MockFetchContactsUseCase();
    const pageSize = ContactsViewModel.pageSize;
    final users = [
      buildUserEntity(5, firstName: 'Tap', lastName: 'Me'),
      buildUserEntity(6, firstName: 'Other', lastName: 'One'),
    ];
    when(
      () => getLocal.call(skip: 0, limit: pageSize, query: ''),
    ).thenAnswer(
      (_) async => SuccessResponse<GetContactsEntity>(
        data: buildPage(const [], total: 0, isFromCache: true),
      ),
    );
    when(() => fetch.call(skip: 0, limit: pageSize, query: '')).thenAnswer(
      (_) async => SuccessResponse<GetContactsEntity>(
        data: buildPage(users, total: 2),
      ),
    );
    viewModel = ContactsViewModel(getLocal, fetch);
    syncViewModel = buildSyncStatusViewModel();
    addTearDown(viewModel.close);
    addTearDown(syncViewModel.close);

    final router = GoRouter(
      initialLocation: AppRoutes.contacts,
      routes: [
        GoRoute(
          path: AppRoutes.contacts,
          builder: (context, state) => MultiBlocProvider(
            providers: [
            BlocProvider<ThemeViewModel>(create: (_) => ThemeViewModel(MockThemeSettings())),
              BlocProvider<ContactsViewModel>.value(value: viewModel),
              BlocProvider<SyncStatusViewModel>.value(value: syncViewModel),
            ],
            child: const ContactsView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.contactDetailsPattern,
          builder: (context, state) => Scaffold(
            body: Column(
              children: [
                Text('details-${state.pathParameters['id']}'),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(popResult),
                  child: const Text('leave'),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: AppTheme.lightTheme),
    );
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();
  }

  testWidgets('tapping a contact opens its details route with its id', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Tap Me'));
    await tester.pumpAndSettle();

    expect(find.text('details-5'), findsOneWidget);
  });

  testWidgets('coming back without deleting leaves the list untouched', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Tap Me'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('leave'));
    await tester.pumpAndSettle();

    expect(find.text('Tap Me'), findsOneWidget);
    expect(find.text(UiConstants.contactDeleted), findsNothing);
  });

  testWidgets('a contact deleted on the details page leaves the list at once', (
    tester,
  ) async {
    await pumpApp(tester, popResult: 5);

    await tester.tap(find.text('Tap Me'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('leave'));
    await tester.pumpAndSettle();

    expect(find.text('Tap Me'), findsNothing);
    expect(find.text('Other One'), findsOneWidget);
    expect(find.text(UiConstants.contactDeleted), findsOneWidget);
  });
}
