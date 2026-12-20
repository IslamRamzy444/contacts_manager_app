import 'package:contacts_manager_app/config/base_state/base_state.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';

class ContactsStates {
  /// Full-screen state: loading (nothing to show yet), error, or the list.
  final BaseState<List<UserEntity>> contactsState;

  /// The search query currently applied (already trimmed).
  final String query;

  /// A sync with the server is running in the background (or pull-to-refresh).
  final bool isRefreshing;

  /// The next page is being loaded (list footer spinner).
  final bool isLoadingMore;

  final bool hasMore;

  /// Server-side position of the next page. It is not the list length: rows
  /// deleted on this device are gone from the list but still count on the
  /// server, so using the length would skip or repeat contacts.
  final int nextSkip;

  /// The last sync failed, so the list shows what is saved on the device.
  final bool syncFailed;

  /// The full-screen error is caused by missing connectivity.
  final bool isNetworkError;

  /// Set when loading the next page failed (list footer shows "Retry").
  final String? loadMoreErrorMessage;

  ContactsStates({
    BaseState<List<UserEntity>>? contactsState,
    this.query = '',
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.nextSkip = 0,
    this.syncFailed = false,
    this.isNetworkError = false,
    this.loadMoreErrorMessage,
  }) : contactsState =
           contactsState ?? BaseState<List<UserEntity>>(isLoading: true);

  List<UserEntity> get contacts => contactsState.data ?? const <UserEntity>[];

  bool get isInitialLoading =>
      contactsState.isLoading == true && contactsState.data == null;

  bool get hasFullScreenError =>
      contactsState.errorMessage != null && contactsState.data == null;

  bool get isEmpty =>
      contactsState.data != null && contactsState.data!.isEmpty;

  ContactsStates copyWith({
    BaseState<List<UserEntity>>? contactsState,
    String? query,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasMore,
    int? nextSkip,
    bool? syncFailed,
    bool? isNetworkError,
    String? loadMoreErrorMessage,
    bool clearLoadMoreError = false,
  }) {
    return ContactsStates(
      contactsState: contactsState ?? this.contactsState,
      query: query ?? this.query,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      nextSkip: nextSkip ?? this.nextSkip,
      syncFailed: syncFailed ?? this.syncFailed,
      isNetworkError: isNetworkError ?? this.isNetworkError,
      loadMoreErrorMessage: clearLoadMoreError
          ? null
          : (loadMoreErrorMessage ?? this.loadMoreErrorMessage),
    );
  }
}
