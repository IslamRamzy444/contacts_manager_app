import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:contacts_manager_app/core/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/fetch_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/get_local_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/contact_fixtures.dart';

class MockGetLocalContactsUseCase extends Mock
    implements GetLocalContactsUseCase {}

class MockFetchContactsUseCase extends Mock implements FetchContactsUseCase {}

void main() {
  testWidgets('tapping a contact opens its details route with its id', (
    tester,
  ) async {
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
    final viewModel = ContactsViewModel(getLocal, fetch);
    addTearDown(viewModel.close);

    final router = GoRouter(
      initialLocation: AppRoutes.contacts,
      routes: [
        GoRoute(
          path: AppRoutes.contacts,
          builder: (context, state) => BlocProvider<ContactsViewModel>.value(
            value: viewModel,
            child: const ContactsView(),
          ),
        ),
        GoRoute(
          path: AppRoutes.contactDetailsPattern,
          builder: (context, state) =>
              Scaffold(body: Text('details-${state.pathParameters['id']}')),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: AppTheme.lightTheme),
    );
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tap Me'));
    await tester.pumpAndSettle();

    expect(find.text('details-5'), findsOneWidget);
  });
}
