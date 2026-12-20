import 'package:hive/hive.dart';
import 'package:contacts_manager_app/core/providers/theme_view_model.dart';
import 'dart:async';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/theme/app_theme.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/fetch_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/get_local_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_card.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/contact_fixtures.dart';
import '../../../helpers/sync_status_test_helpers.dart';

class MockGetLocalContactsUseCase extends Mock
    implements GetLocalContactsUseCase {}

class MockFetchContactsUseCase extends Mock implements FetchContactsUseCase {}

class MockThemeSettings extends Mock implements Box<String> {}

void main() {
  late MockGetLocalContactsUseCase getLocal;
  late MockFetchContactsUseCase fetch;
  late ContactsViewModel viewModel;
  late SyncStatusViewModel syncViewModel;

  const pageSize = ContactsViewModel.pageSize;
  const offlineError = RemoteException(
    message: 'Connection error',
    isNetworkError: true,
  );

  setUp(() {
    getLocal = MockGetLocalContactsUseCase();
    fetch = MockFetchContactsUseCase();
    viewModel = ContactsViewModel(getLocal, fetch);
    syncViewModel = buildSyncStatusViewModel();
  });

  tearDown(() async {
    await viewModel.close();
    await syncViewModel.close();
  });

  void stubLocal(List<UserEntity> users, {String query = ''}) {
    when(
      () => getLocal.call(skip: 0, limit: pageSize, query: query),
    ).thenAnswer(
      (_) async => SuccessResponse<GetContactsEntity>(
        data: buildPage(users, total: users.length, isFromCache: true),
      ),
    );
  }

  void stubFetch(List<UserEntity> users, {String query = ''}) {
    when(
      () => fetch.call(skip: 0, limit: pageSize, query: query),
    ).thenAnswer(
      (_) async => SuccessResponse<GetContactsEntity>(
        data: buildPage(users, total: users.length),
      ),
    );
  }

  void stubFetchOffline({String query = ''}) {
    when(
      () => fetch.call(skip: 0, limit: pageSize, query: query),
    ).thenAnswer(
      (_) async => ErrorResponse<GetContactsEntity>(error: offlineError),
    );
  }

  Future<void> pumpView(
    WidgetTester tester, {
    double textScale = 1.0,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ThemeViewModel>(create: (_) => ThemeViewModel(MockThemeSettings())),
            BlocProvider<ContactsViewModel>.value(value: viewModel),
            BlocProvider<SyncStatusViewModel>.value(value: syncViewModel),
          ],
          child: const ContactsView(),
        ),
      ),
    );
  }

  testWidgets('shows a progress indicator while the first load is running', (
    tester,
  ) async {
    final pending = Completer<BaseResponse<GetContactsEntity>>();
    stubLocal(const []);
    when(
      () => fetch.call(skip: 0, limit: pageSize, query: ''),
    ).thenAnswer((_) => pending.future);

    await pumpView(tester);
    unawaited(viewModel.doIntent(LoadContactsEvent()));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ContactCard), findsNothing);
  });

  testWidgets('shows name, email and phone for every loaded contact', (
    tester,
  ) async {
    stubLocal(const []);
    stubFetch([
      buildUserEntity(
        1,
        firstName: 'Emily',
        lastName: 'Johnson',
        email: 'emily@x.com',
        phone: '+81 965-431-3024',
      ),
      buildUserEntity(2, firstName: 'Michael', lastName: 'Williams'),
    ]);

    await pumpView(tester);
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();

    expect(find.text('Emily Johnson'), findsOneWidget);
    expect(find.text('emily@x.com'), findsOneWidget);
    expect(find.text('+81 965-431-3024'), findsOneWidget);
    expect(find.text('Michael Williams'), findsOneWidget);
    expect(find.byType(ContactCard), findsNWidgets(2));
  });

  testWidgets('copes with contacts that have missing fields', (tester) async {
    stubLocal(const []);
    stubFetch([UserEntity(id: 1), UserEntity(id: 2, firstName: 'Only')]);

    await pumpView(tester);
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();

    expect(find.text(UiConstants.unnamedContact), findsOneWidget);
    expect(find.text('Only'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the empty state when there are no contacts', (
    tester,
  ) async {
    stubLocal(const []);
    stubFetch(const []);

    await pumpView(tester);
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();

    expect(find.text(UiConstants.emptyContactsTitle), findsOneWidget);
  });

  testWidgets(
    'first launch offline: shows the no-connection state, retry reloads',
    (tester) async {
      stubLocal(const []);
      stubFetchOffline();

      await pumpView(tester);
      await viewModel.doIntent(LoadContactsEvent());
      await tester.pumpAndSettle();

      expect(find.text(UiConstants.noConnectionTitle), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      stubFetch([buildUserEntity(1, firstName: 'Back', lastName: 'Online')]);
      await tester.tap(find.text(UiConstants.retry));
      await tester.pumpAndSettle();

      expect(find.text(UiConstants.noConnectionTitle), findsNothing);
      expect(find.text('Back Online'), findsOneWidget);
    },
  );

  testWidgets('offline with saved contacts: list plus a sync-failed notice', (
    tester,
  ) async {
    stubLocal([buildUserEntity(1, firstName: 'Saved', lastName: 'Contact')]);
    stubFetchOffline();

    await pumpView(tester);
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();

    expect(find.text('Saved Contact'), findsOneWidget);
    expect(find.text(UiConstants.syncFailedBanner), findsOneWidget);
    expect(find.text(UiConstants.noConnectionTitle), findsNothing);
  });

  testWidgets('typing in the search field searches after the debounce', (
    tester,
  ) async {
    stubLocal(buildUserEntities(1, 3));
    stubFetch(buildUserEntities(1, 3));
    stubLocal(const [], query: 'ann');
    stubFetch([buildUserEntity(9, firstName: 'Ann', lastName: 'Lee')], query: 'ann');

    await pumpView(tester);
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ann');
    // Nothing is requested before the debounce has elapsed.
    await tester.pump(const Duration(milliseconds: 100));
    verifyNever(() => fetch.call(skip: 0, limit: pageSize, query: 'ann'));

    await tester.pump(ContactsViewModel.searchDebounce);
    await tester.pumpAndSettle();

    verify(() => fetch.call(skip: 0, limit: pageSize, query: 'ann')).called(1);
    expect(find.text('Ann Lee'), findsOneWidget);
    expect(find.byType(ContactCard), findsOneWidget);
  });

  testWidgets('shows the no-matches state for a search without results', (
    tester,
  ) async {
    stubLocal(buildUserEntities(1, 2));
    stubFetch(buildUserEntities(1, 2));
    stubLocal(const [], query: 'zzz');
    stubFetch(const [], query: 'zzz');

    await pumpView(tester);
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(ContactsViewModel.searchDebounce);
    await tester.pumpAndSettle();

    expect(find.text(UiConstants.emptySearchTitle), findsOneWidget);
    expect(find.text(UiConstants.emptySearchMessage('zzz')), findsOneWidget);
  });

  testWidgets('very long names and large text do not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    stubLocal(const []);
    stubFetch([
      buildUserEntity(
        1,
        firstName: 'Bartholomew-Maximilian-Alexander-Christopherson',
        lastName: 'Wolfeschlegelsteinhausenbergerdorff-Çelebi-Ñandú-李小龍',
        email: 'a.very.long.email.address.that.keeps.going@subdomain.example-company.com',
      ),
    ]);

    await pumpView(tester, textScale: 2.0);
    await viewModel.doIntent(LoadContactsEvent());
    await tester.pumpAndSettle();

    expect(find.byType(ContactCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
