abstract class AppRoutes {
  static const String contacts = '/contacts';
  static const String contactDetails = '/contact_details';

  /// Route pattern registered in the router.
  static const String contactDetailsPattern = '$contactDetails/:id';

  /// Concrete location for one contact, used with `context.push`.
  static String contactDetailsPath(int id) => '$contactDetails/$id';
  static const String createContact = '/create_contact';
  static const String editContact = '/edit_contact';
}
