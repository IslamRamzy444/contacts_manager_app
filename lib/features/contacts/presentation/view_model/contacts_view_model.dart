import 'dart:async';

import 'package:contacts_manager_app/config/base_response/base_response.dart';
import 'package:contacts_manager_app/config/base_state/base_state.dart';
import 'package:contacts_manager_app/config/error/app_exception.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/get_contacts_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/fetch_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/domain/use_cases/get_local_contacts_use_case.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ContactsViewModel extends Cubit<ContactsStates> {
  final GetLocalContactsUseCase _getLocalContactsUseCase;
  final FetchContactsUseCase _fetchContactsUseCase;

  ContactsViewModel(this._getLocalContactsUseCase, this._fetchContactsUseCase)
    : super(ContactsStates());

  static const int pageSize = 20;
  static const Duration searchDebounce = Duration(milliseconds: 350);

  Timer? _debounceTimer;

  /// Bumped by every load / refresh / search. A response that comes back for
  /// an older id is stale (the user has moved on) and is dropped.
  int _requestId = 0;

  Future<void> doIntent(ContactsEvents event) async {
    switch (event) {
      case LoadContactsEvent():
        await _load();
      case RefreshContactsEvent():
        await _refresh();
      case LoadMoreContactsEvent():
        await _loadMore(isRetry: event.isRetry);
      case SearchQueryChangedEvent():
        _onQueryChanged(event.query);
      case ContactDeletedEvent():
        _onContactDeleted(event.contactId);
    }
  }

  // ---------------------------------------------------------------------------
  // Search (debounced)
  // ---------------------------------------------------------------------------

  void _onQueryChanged(String rawQuery) {
    final query = rawQuery.trim();
    _debounceTimer?.cancel();
    if (query == state.query) return;
    if (query.isEmpty) {
      // Clearing the field is applied at once, there is nothing to wait for.
      _applyQuery(query);
      return;
    }
    _debounceTimer = Timer(searchDebounce, () => _applyQuery(query));
  }

  void _applyQuery(String query) {
    if (isClosed || query == state.query) return;
    emit(state.copyWith(query: query));
    unawaited(_load());
  }

  // ---------------------------------------------------------------------------
  // Load page one: saved contacts first, then sync with the server
  // ---------------------------------------------------------------------------

  Future<void> _load() async {
    final requestId = ++_requestId;
    final query = state.query;
    final hasVisibleList = state.contactsState.data != null;

    emit(
      state.copyWith(
        contactsState: hasVisibleList
            ? state.contactsState
            : BaseState<List<UserEntity>>(isLoading: true),
        isRefreshing: true,
        isLoadingMore: false,
        clearLoadMoreError: true,
      ),
    );

    // 1. What is saved on the device is shown immediately.
    List<UserEntity>? cachedUsers;
    var cachedHasMore = false;
    final cached = await _getLocalContactsUseCase.call(
      skip: 0,
      limit: pageSize,
      query: query,
    );
    if (_isStale(requestId)) return;
    if (cached case SuccessResponse<GetContactsEntity>(:final data)) {
      final users = data.users ?? <UserEntity>[];
      cachedUsers = users;
      cachedHasMore = _hasMore(data, skip: 0, loaded: users.length);
      if (users.isNotEmpty) {
        emit(
          state.copyWith(
            contactsState: BaseState<List<UserEntity>>(
              isLoading: false,
              data: users,
            ),
            hasMore: cachedHasMore,
            nextSkip: pageSize,
          ),
        );
      } else {
        emit(
          state.copyWith(
            contactsState: BaseState<List<UserEntity>>(isLoading: true),
          ),
        );
      }
    }

    // 2. Then page one is synced with the server.
    final remote = await _fetchContactsUseCase.call(
      skip: 0,
      limit: pageSize,
      query: query,
    );
    if (_isStale(requestId)) return;

    switch (remote) {
      case SuccessResponse<GetContactsEntity>():
        final users = remote.data.users ?? <UserEntity>[];
        emit(
          state.copyWith(
            contactsState: BaseState<List<UserEntity>>(
              isLoading: false,
              data: users,
            ),
            isRefreshing: false,
            syncFailed: false,
            isNetworkError: false,
            hasMore: _hasMore(remote.data, skip: 0, loaded: users.length),
            nextSkip: pageSize,
          ),
        );
      case ErrorResponse<GetContactsEntity>():
        // Offline while searching with no match saved is a legitimate
        // "no results"; offline on the very first run with nothing saved is
        // an error the user can retry.
        final canShowSaved =
            cachedUsers != null && (cachedUsers.isNotEmpty || query.isNotEmpty);
        if (canShowSaved) {
          emit(
            state.copyWith(
              contactsState: BaseState<List<UserEntity>>(
                isLoading: false,
                data: cachedUsers,
              ),
              isRefreshing: false,
              syncFailed: true,
              hasMore: cachedHasMore,
              nextSkip: pageSize,
            ),
          );
        } else {
          emit(
            state.copyWith(
              contactsState: BaseState<List<UserEntity>>(
                isLoading: false,
                errorMessage: remote.error.message,
              ),
              isRefreshing: false,
              syncFailed: false,
              isNetworkError: _isNetworkError(remote.error),
              hasMore: false,
            ),
          );
        }
    }
  }

  // ---------------------------------------------------------------------------
  // Pull to refresh: re-sync page one
  // ---------------------------------------------------------------------------

  Future<void> _refresh() async {
    if (state.contactsState.data == null) {
      // Nothing is shown yet: a refresh is just a (re)load.
      if (state.contactsState.isLoading == true) return;
      await _load();
      return;
    }

    final requestId = ++_requestId;
    emit(
      state.copyWith(
        isRefreshing: true,
        isLoadingMore: false,
        clearLoadMoreError: true,
      ),
    );

    final remote = await _fetchContactsUseCase.call(
      skip: 0,
      limit: pageSize,
      query: state.query,
    );
    if (_isStale(requestId)) return;

    switch (remote) {
      case SuccessResponse<GetContactsEntity>():
        final users = remote.data.users ?? <UserEntity>[];
        emit(
          state.copyWith(
            contactsState: BaseState<List<UserEntity>>(
              isLoading: false,
              data: users,
            ),
            isRefreshing: false,
            syncFailed: false,
            hasMore: _hasMore(remote.data, skip: 0, loaded: users.length),
            nextSkip: pageSize,
          ),
        );
      case ErrorResponse<GetContactsEntity>():
        emit(state.copyWith(isRefreshing: false, syncFailed: true));
    }
  }

  // ---------------------------------------------------------------------------
  // Infinite scroll
  // ---------------------------------------------------------------------------

  Future<void> _loadMore({required bool isRetry}) async {
    if (state.isLoadingMore ||
        state.isRefreshing ||
        !state.hasMore ||
        state.contacts.isEmpty) {
      return;
    }
    // After a failure only the "Retry" button tries again, otherwise merely
    // scrolling would hammer the network while offline.
    if (state.loadMoreErrorMessage != null && !isRetry) return;

    final requestId = _requestId;
    final query = state.query;
    final skip = state.nextSkip;

    emit(state.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    final remote = await _fetchContactsUseCase.call(
      skip: skip,
      limit: pageSize,
      query: query,
    );
    if (_isStale(requestId)) return;

    switch (remote) {
      case SuccessResponse<GetContactsEntity>():
        final added = _appendPage(remote.data, skip: skip, syncFailed: false);
        // A whole page can be made of contacts deleted on this device; the
        // list would not grow and nothing would trigger the next page.
        if (!added && state.hasMore) await _loadMore(isRetry: false);
      case ErrorResponse<GetContactsEntity>():
        // The connection dropped: serve the next page from the device if it
        // has one, otherwise let the user retry from the footer.
        final local = await _getLocalContactsUseCase.call(
          skip: skip,
          limit: pageSize,
          query: query,
        );
        if (_isStale(requestId)) return;
        if (local case SuccessResponse<GetContactsEntity>(:final data)) {
          if ((data.users ?? <UserEntity>[]).isNotEmpty) {
            final added = _appendPage(data, skip: skip, syncFailed: true);
            if (!added && state.hasMore) await _loadMore(isRetry: false);
            return;
          }
        }
        emit(
          state.copyWith(
            isLoadingMore: false,
            loadMoreErrorMessage: remote.error.message,
          ),
        );
    }
  }

  /// Returns whether the page added at least one contact to the list.
  bool _appendPage(
    GetContactsEntity page, {
    required int skip,
    required bool syncFailed,
  }) {
    final pageUsers = page.users ?? <UserEntity>[];
    final knownIds = state.contacts.map((user) => user.id).toSet();
    // Guards against a page overlapping the ones already shown.
    final newUsers = pageUsers.where(
      (user) => user.id == null || !knownIds.contains(user.id),
    );
    final added = newUsers.toList();
    emit(
      state.copyWith(
        contactsState: BaseState<List<UserEntity>>(
          isLoading: false,
          data: [...state.contacts, ...added],
        ),
        isLoadingMore: false,
        syncFailed: syncFailed,
        hasMore: _hasMore(page, skip: skip, loaded: pageUsers.length),
        nextSkip: skip + pageSize,
      ),
    );
    return added.isNotEmpty;
  }

  // ---------------------------------------------------------------------------
  // Deleted on the details screen
  // ---------------------------------------------------------------------------

  void _onContactDeleted(int contactId) {
    if (!state.contacts.any((contact) => contact.id == contactId)) return;
    final remaining = state.contacts
        .where((contact) => contact.id != contactId)
        .toList();
    emit(
      state.copyWith(
        contactsState: BaseState<List<UserEntity>>(
          isLoading: false,
          data: remaining,
        ),
      ),
    );
    // Everything shown was deleted but the server has more: fetch them
    // instead of showing "no contacts".
    if (remaining.isEmpty && state.hasMore) unawaited(_load());
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  bool _isStale(int requestId) => isClosed || requestId != _requestId;

  bool _hasMore(
    GetContactsEntity page, {
    required int skip,
    required int loaded,
  }) {
    // Pages are always asked for with `pageSize`, and positions count deleted
    // contacts too, so the window ends at skip + pageSize.
    final total = page.total;
    if (total != null) return skip + pageSize < total;
    return loaded >= pageSize;
  }

  bool _isNetworkError(AppException error) {
    return error is RemoteException && error.isNetworkError;
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
