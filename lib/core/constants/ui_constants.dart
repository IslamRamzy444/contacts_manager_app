/// Every user-facing string of the app lives here (no literals in widgets).
abstract class UiConstants {
  // Form validation
  static const String requiredField = 'This field is required.';
  static const String validEmail = 'Enter a valid email address.';
  static const String validPhone = 'Enter a valid phone number.';
  static const String validPassword =
      'Password must be at least 8 characters and contain letters and numbers.';
  static const String passwordsMismatch = 'Passwords do not match.';
  static const String validUserName = 'Enter a valid username.';

  // Contacts screen
  static const String contactsTitle = 'Contacts';
  static const String searchHint = 'Search by name or email';
  static const String clearSearch = 'Clear search';
  static const String unnamedContact = 'Unnamed contact';
  static const String retry = 'Retry';

  // Contact details
  static const String contactDetailsTitle = 'Contact details';
  static const String contactSection = 'Contact';
  static const String personalSection = 'Personal';
  static const String addressSection = 'Address';
  static const String workSection = 'Work';
  static const String emailLabel = 'Email';
  static const String phoneLabel = 'Phone';
  static const String ageLabel = 'Age';
  static const String genderLabel = 'Gender';
  static const String birthDateLabel = 'Birth date';
  static const String streetLabel = 'Street';
  static const String cityLabel = 'City';
  static const String stateLabel = 'State';
  static const String postalCodeLabel = 'Postal code';
  static const String countryLabel = 'Country';
  static const String companyLabel = 'Company';
  static const String jobTitleLabel = 'Job title';
  static const String departmentLabel = 'Department';

  // Delete
  static const String deleteContactTooltip = 'Delete contact';
  static const String deleteDialogTitle = 'Delete contact?';
  static String deleteDialogMessage(String name) =>
      '"$name" will be removed from your contacts.';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String contactDeleted = 'Contact deleted';
  static const String deleteFailed =
      "Couldn't delete the contact. Please try again.";

  // Sync status
  static String pendingChanges(int count) => count == 1
      ? '1 change waiting to sync'
      : '$count changes waiting to sync';
  static String failedChanges(int count) => count == 1
      ? "1 change couldn't be synced"
      : "$count changes couldn't be synced";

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
  static const String createContactTitle = 'Create contact';
  static const String editContactTitle = 'Edit contact';
  static const String firstNameLabel = 'First name';
  static const String lastNameLabel = 'Last name';
  static const String saveContact = 'Save contact';
  static const String contactSaveFailed = 'Could not save contact';
  static const String addContactTooltip = 'Add contact';
  static const String editContactTooltip = 'Edit contact';
  static const String switchToDark = 'Switch to dark theme';
  static const String switchToLight = 'Switch to light theme';
  static const String themeSaveFailed = 'Could not save theme preference';
}
