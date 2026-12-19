import 'dart:async';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/fetch_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/get_local_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_states.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/contact_fixtures.dart';

class MockGetLocalContactsUseCase extends Mock
    implements GetLocalContactsUseCase {}

class MockFetchContactsUseCase extends Mock implements FetchContactsUseCase {}

void main() {
  late MockGetLocalContactsUseCase getLocal;
  late MockFetchContactsUseCase fetch;
  late ContactsViewModel viewModel;

  const pageSize = ContactsViewModel.pageSize;
  const offlineError = RemoteException(
    message: 'Connection error',
    isNetworkError: true,
  );

  setUp(() {
    getLocal = MockGetLocalContactsUseCase();
    fetch = MockFetchContactsUseCase();
    viewModel = ContactsViewModel(getLocal, fetch);
  });

  tearDown(() => viewModel.close());

  // ---- stubbing helpers -----------------------------------------------------

  void stubLocal(
    GetContactsEntity page, {
    int skip = 0,
    String query = '',
  }) {
    when(
      () => getLocal.call(skip: skip, limit: pageSize, query: query),
    ).thenAnswer(
      (_) async => SuccessResponse<GetContactsEntity>(data: page),
    );
  }

  void stubLocalEmpty({int skip = 0, String query = ''}) {
    stubLocal(
      buildPage(const [], total: 0, skip: skip, isFromCache: true),
      skip: skip,
      query: query,
    );
  }

  void stubFetch(
    GetContactsEntity page, {
    int skip = 0,
    String query = '',
  }) {
    when(
      () => fetch.call(skip: skip, limit: pageSize, query: query),
    ).thenAnswer(
      (_) async => SuccessResponse<GetContactsEntity>(data: page),
    );
  }

  void stubFetchError({int skip = 0, String query = ''}) {
    when(
      () => fetch.call(skip: skip, limit: pageSize, query: query),
    ).thenAnswer(
      (_) async => ErrorResponse<GetContactsEntity>(error: offlineError),
    );
  }

  List<int?> ids(ContactsStates state) =>
      state.contacts.map((user) => user.id).toList();

  /// Loads page one (20 of 45 contacts) so pagination tests can start there.
  Future<void> loadFirstPage() async {
    stubLocalEmpty();
    stubFetch(buildPage(buildUserEntities(1, pageSize), total: 45));
    await viewModel.doIntent(LoadContactsEvent());
  }

  // ---- initial load ---------------------------------------------------------

  group('initial load', () {
    test('starts in the loading state', () {
      expect(viewModel.state.isInitialLoading, isTrue);
    });

    test('shows the first page from the server when nothing is saved', () async {
      stubLocalEmpty();
      stubFetch(buildPage(buildUserEntities(1, pageSize), total: 45));

      await viewModel.doIntent(LoadContactsEvent());

      expect(viewModel.state.contacts, hasLength(pageSize));
      expect(viewModel.state.isInitialLoading, isFalse);
      expect(viewModel.state.isRefreshing, isFalse);
      expect(viewModel.state.syncFailed, isFalse);
      expect(viewModel.state.hasMore, isTrue);
    });

    test('shows saved contacts first, then replaces them after the sync', () async {
      stubLocal(
        buildPage(buildUserEntities(1, 2), total: 3, isFromCache: true),
      );
      stubFetch(buildPage(buildUserEntities(1, 3), total: 3));
      final emitted = <ContactsStates>[];
      final subscription = viewModel.stream.listen(emitted.add);

      await viewModel.doIntent(LoadContactsEvent());
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      final savedFirst = emitted.firstWhere((s) => s.contacts.isNotEmpty);
      expect(ids(savedFirst), [1, 2]);
      expect(savedFirst.isRefreshing, isTrue);
      expect(ids(viewModel.state), [1, 2, 3]);
      expect(viewModel.state.isRefreshing, isFalse);
      expect(viewModel.state.hasMore, isFalse);
    });

    test('offline with saved contacts: keeps them and flags the failed sync', () async {
      stubLocal(
        buildPage(buildUserEntities(1, 3), total: 3, isFromCache: true),
      );
      stubFetchError();

      await viewModel.doIntent(LoadContactsEvent());

      expect(ids(viewModel.state), [1, 2, 3]);
      expect(viewModel.state.syncFailed, isTrue);
      expect(viewModel.state.isRefreshing, isFalse);
      expect(viewModel.state.hasFullScreenError, isFalse);
    });

    test('offline on first run with an empty cache: network error state', () async {
      stubLocalEmpty();
      stubFetchError();

      await viewModel.doIntent(LoadContactsEvent());

      expect(viewModel.state.hasFullScreenError, isTrue);
      expect(viewModel.state.isNetworkError, isTrue);
      expect(viewModel.state.isInitialLoading, isFalse);
      expect(viewModel.state.contacts, isEmpty);
    });

    test('a server error with an empty cache is not flagged as offline', () async {
      stubLocalEmpty();
      when(
        () => fetch.call(skip: 0, limit: pageSize, query: ''),
      ).thenAnswer(
        (_) async => ErrorResponse<GetContactsEntity>(
          error: const RemoteException(message: 'Bad response (500)'),
        ),
      );

      await viewModel.doIntent(LoadContactsEvent());

      expect(viewModel.state.hasFullScreenError, isTrue);
      expect(viewModel.state.isNetworkError, isFalse);
    });

    test('retry after an error loads the list', () async {
      stubLocalEmpty();
      stubFetchError();
      await viewModel.doIntent(LoadContactsEvent());
      expect(viewModel.state.hasFullScreenError, isTrue);

      stubFetch(buildPage(buildUserEntities(1, 5), total: 5));
      await viewModel.doIntent(LoadContactsEvent());

      expect(viewModel.state.hasFullScreenError, isFalse);
      expect(viewModel.state.contacts, hasLength(5));
    });

    test('an empty server answer is an empty list, not an error', () async {
      stubLocalEmpty();
      stubFetch(buildPage(const [], total: 0));

      await viewModel.doIntent(LoadContactsEvent());

      expect(viewModel.state.isEmpty, isTrue);
      expect(viewModel.state.hasMore, isFalse);
    });
  });

  // ---- refresh --------------------------------------------------------------

  group('pull to refresh', () {
    test('replaces the list with a fresh page one', () async {
      await loadFirstPage();
      stubFetch(buildPage(buildUserEntities(100, 3), total: 3));

      await viewModel.doIntent(RefreshContactsEvent());

      expect(ids(viewModel.state), [100, 101, 102]);
      expect(viewModel.state.syncFailed, isFalse);
      expect(viewModel.state.hasMore, isFalse);
    });

    test('a failed refresh keeps the list and flags the failed sync', () async {
      await loadFirstPage();
      stubFetchError();

      await viewModel.doIntent(RefreshContactsEvent());

      expect(viewModel.state.contacts, hasLength(pageSize));
      expect(viewModel.state.syncFailed, isTrue);
      expect(viewModel.state.isRefreshing, isFalse);
    });
  });

  // ---- pagination -----------------------------------------------------------

  group('load more', () {
    test('appends the next page and skips contacts already shown', () async {
      await loadFirstPage();
      // The next page overlaps by one contact (id 20).
      stubFetch(
        buildPage(buildUserEntities(20, pageSize), total: 45, skip: pageSize),
        skip: pageSize,
      );

      await viewModel.doIntent(LoadMoreContactsEvent());

      expect(viewModel.state.contacts, hasLength(39));
      expect(ids(viewModel.state).toSet(), hasLength(39));
      expect(viewModel.state.isLoadingMore, isFalse);
      expect(viewModel.state.hasMore, isTrue);
    });

    test('stops when the server has no more contacts', () async {
      await loadFirstPage();
      stubFetch(
        buildPage(buildUserEntities(21, 20), total: 45, skip: pageSize),
        skip: pageSize,
      );
      await viewModel.doIntent(LoadMoreContactsEvent());
      expect(viewModel.state.hasMore, isTrue);

      stubFetch(
        buildPage(buildUserEntities(41, 5), total: 45, skip: 40),
        skip: 40,
      );
      await viewModel.doIntent(LoadMoreContactsEvent());

      expect(viewModel.state.contacts, hasLength(45));
      expect(viewModel.state.hasMore, isFalse);
    });

    test('connection drops mid-pagination: footer error, list is kept', () async {
      await loadFirstPage();
      stubFetchError(skip: pageSize);
      stubLocalEmpty(skip: pageSize);

      await viewModel.doIntent(LoadMoreContactsEvent());

      expect(viewModel.state.contacts, hasLength(pageSize));
      expect(viewModel.state.loadMoreErrorMessage, isNotNull);
      expect(viewModel.state.isLoadingMore, isFalse);
      expect(viewModel.state.hasMore, isTrue);
    });

    test('scrolling alone does not retry after a failure, the button does', () async {
      await loadFirstPage();
      stubFetchError(skip: pageSize);
      stubLocalEmpty(skip: pageSize);
      await viewModel.doIntent(LoadMoreContactsEvent());

      await viewModel.doIntent(LoadMoreContactsEvent());
      verify(
        () => fetch.call(skip: pageSize, limit: pageSize, query: ''),
      ).called(1);

      stubFetch(
        buildPage(buildUserEntities(21, 20), total: 45, skip: pageSize),
        skip: pageSize,
      );
      await viewModel.doIntent(LoadMoreContactsEvent(isRetry: true));

      expect(viewModel.state.contacts, hasLength(40));
      expect(viewModel.state.loadMoreErrorMessage, isNull);
    });

    test('offline: the next page is served from the saved contacts', () async {
      await loadFirstPage();
      stubFetchError(skip: pageSize);
      stubLocal(
        buildPage(
          buildUserEntities(21, 10),
          total: 45,
          skip: pageSize,
          isFromCache: true,
        ),
        skip: pageSize,
      );

      await viewModel.doIntent(LoadMoreContactsEvent());

      expect(viewModel.state.contacts, hasLength(30));
      expect(viewModel.state.syncFailed, isTrue);
      expect(viewModel.state.loadMoreErrorMessage, isNull);
    });

    test('does nothing when there is no further page', () async {
      stubLocalEmpty();
      stubFetch(buildPage(buildUserEntities(1, 5), total: 5));
      await viewModel.doIntent(LoadContactsEvent());

      await viewModel.doIntent(LoadMoreContactsEvent());

      verifyNever(() => fetch.call(skip: 5, limit: pageSize, query: ''));
    });
  });

  // ---- search ---------------------------------------------------------------

  group('search', () {
    const wait = Duration(milliseconds: 450); // debounce + a margin

    test('rapid typing sends a single request for the final text', () async {
      stubLocalEmpty(query: 'abc');
      stubFetch(buildPage(buildUserEntities(1, 2), total: 2), query: 'abc');

      await viewModel.doIntent(SearchQueryChangedEvent('a'));
      await viewModel.doIntent(SearchQueryChangedEvent('ab'));
      await viewModel.doIntent(SearchQueryChangedEvent('abc'));
      await Future<void>.delayed(wait);

      verify(() => fetch.call(skip: 0, limit: pageSize, query: 'abc')).called(1);
      verifyNever(() => fetch.call(skip: 0, limit: pageSize, query: 'a'));
      verifyNever(() => fetch.call(skip: 0, limit: pageSize, query: 'ab'));
      expect(viewModel.state.query, 'abc');
      expect(ids(viewModel.state), [1, 2]);
    });

    test('a stale response from an earlier query is ignored', () async {
      final slowAnswer = Completer<BaseResponse<GetContactsEntity>>();
      stubLocalEmpty(query: 'ab');
      stubLocalEmpty(query: 'abc');
      when(
        () => fetch.call(skip: 0, limit: pageSize, query: 'ab'),
      ).thenAnswer((_) => slowAnswer.future);
      stubFetch(buildPage(buildUserEntities(50, 1), total: 1), query: 'abc');

      await viewModel.doIntent(SearchQueryChangedEvent('ab'));
      await Future<void>.delayed(wait); // "ab" is now in flight
      await viewModel.doIntent(SearchQueryChangedEvent('abc'));
      await Future<void>.delayed(wait); // "abc" has been answered
      expect(ids(viewModel.state), [50]);

      // The slow "ab" answer finally arrives and must not overwrite "abc".
      slowAnswer.complete(
        SuccessResponse<GetContactsEntity>(
          data: buildPage(buildUserEntities(1, 3), total: 3),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.query, 'abc');
      expect(ids(viewModel.state), [50]);
    });

    test('offline: search runs against the saved contacts', () async {
      stubLocal(
        buildPage(buildUserEntities(3, 1), total: 1, isFromCache: true),
        query: 'ann',
      );
      stubFetchError(query: 'ann');

      await viewModel.doIntent(SearchQueryChangedEvent('ann'));
      await Future<void>.delayed(wait);

      expect(ids(viewModel.state), [3]);
      expect(viewModel.state.syncFailed, isTrue);
      expect(viewModel.state.hasFullScreenError, isFalse);
    });

    test('offline with no saved match shows "no results", not an error', () async {
      stubLocalEmpty(query: 'zzz');
      stubFetchError(query: 'zzz');

      await viewModel.doIntent(SearchQueryChangedEvent('zzz'));
      await Future<void>.delayed(wait);

      expect(viewModel.state.isEmpty, isTrue);
      expect(viewModel.state.hasFullScreenError, isFalse);
    });

    test('clearing the search restores the full list at once', () async {
      await loadFirstPage();
      stubLocalEmpty(query: 'zzz');
      stubFetch(buildPage(const [], total: 0), query: 'zzz');
      await viewModel.doIntent(SearchQueryChangedEvent('zzz'));
      await Future<void>.delayed(wait);
      expect(viewModel.state.isEmpty, isTrue);

      await viewModel.doIntent(SearchQueryChangedEvent(''));
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.query, isEmpty);
      expect(viewModel.state.contacts, hasLength(pageSize));
    });
  });

  // ---- deleted contacts -----------------------------------------------------

  group('deleted contacts', () {
    test('the row is removed at once', () async {
      await loadFirstPage();

      await viewModel.doIntent(ContactDeletedEvent(3));

      expect(viewModel.state.contacts, hasLength(pageSize - 1));
      expect(ids(viewModel.state), isNot(contains(3)));
    });

    test('the next page still starts at the server position', () async {
      await loadFirstPage();
      await viewModel.doIntent(ContactDeletedEvent(3));
      // 19 rows are shown, but the server position of the next page is 20.
      stubFetch(
        buildPage(buildUserEntities(21, 20), total: 45, skip: pageSize),
        skip: pageSize,
      );

      await viewModel.doIntent(LoadMoreContactsEvent());

      verify(
        () => fetch.call(skip: pageSize, limit: pageSize, query: ''),
      ).called(1);
      expect(viewModel.state.contacts, hasLength(39));
    });

    test('deleting an id that is not shown changes nothing', () async {
      await loadFirstPage();

      await viewModel.doIntent(ContactDeletedEvent(999));

      expect(viewModel.state.contacts, hasLength(pageSize));
    });

    test('removing the last shown row reloads when the server has more', () async {
      stubLocalEmpty();
      stubFetch(buildPage(buildUserEntities(1, 1), total: 45));
      await viewModel.doIntent(LoadContactsEvent());
      stubFetch(buildPage(buildUserEntities(2, 3), total: 45));

      await viewModel.doIntent(ContactDeletedEvent(1));
      await Future<void>.delayed(Duration.zero);

      expect(ids(viewModel.state), [2, 3, 4]);
    });

    test('a page made only of deleted contacts moves on to the next one', () async {
      await loadFirstPage();
      // Server positions 20-39 were all deleted here: an empty page.
      stubFetch(
        buildPage(const [], total: 45, skip: pageSize),
        skip: pageSize,
      );
      stubFetch(
        buildPage(buildUserEntities(41, 5), total: 45, skip: 40),
        skip: 40,
      );

      await viewModel.doIntent(LoadMoreContactsEvent());

      expect(viewModel.state.contacts, hasLength(25));
      expect(viewModel.state.hasMore, isFalse);
    });
  });
}
