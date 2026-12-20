sealed class ContactsEvents {}

/// First load of the screen, or a retry after a full-screen error.
/// Shows what is saved on the device right away, then syncs page one.
class LoadContactsEvent extends ContactsEvents {}

/// Pull-to-refresh: re-syncs page one with the server.
class RefreshContactsEvent extends ContactsEvents {}

/// Infinite scroll. [isRetry] is true when the user taps "Retry" in the
/// footer after a failed attempt (scrolling alone never retries).
class LoadMoreContactsEvent extends ContactsEvents {
  final bool isRetry;

  LoadMoreContactsEvent({this.isRetry = false});
}

/// The user deleted this contact on the details screen: drop its row now.
class ContactDeletedEvent extends ContactsEvents {
  final int contactId;

  ContactDeletedEvent(this.contactId);
}

/// Raw text of the search field. Debouncing happens in the view model.
class SearchQueryChangedEvent extends ContactsEvents {
  final String query;

  SearchQueryChangedEvent(this.query);
}
