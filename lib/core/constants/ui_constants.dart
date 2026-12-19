/// Every user-facing string of the app lives here (no literals in widgets).
abstract class UiConstants {
  // Contacts screen
  static const String contactsTitle = 'Contacts';
  static const String searchHint = 'Search by name or email';
  static const String clearSearch = 'Clear search';
  static const String unnamedContact = 'Unnamed contact';
  static const String retry = 'Retry';

  // Error / offline
  static const String noConnectionTitle = 'No internet connection';
  static const String noConnectionMessage =
      'Connect to the internet to load your contacts. Contacts you have '
      'already loaded stay available on this device.';
  static const String genericErrorTitle = 'Something went wrong';
  static const String syncFailedBanner =
      "Couldn't sync. Showing contacts saved on this device.";
  static const String loadMoreFailed = "Couldn't load more contacts.";

  // Empty states
  static const String emptyContactsTitle = 'No contacts yet';
  static const String emptyContactsMessage =
      'Pull down to refresh and try again.';
  static const String emptySearchTitle = 'No matches found';
  static String emptySearchMessage(String query) =>
      'Nothing matches "$query". Try a different name or email.';
}
