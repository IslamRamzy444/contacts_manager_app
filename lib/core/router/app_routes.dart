abstract class AppRoutes {
  static const String contacts = '/contacts';
  static const String contactDetails = '/contact_details';

  /// Route pattern registered in the router.
  static const String contactDetailsPattern = '$contactDetails/:id';

  /// Concrete location for one contact, used with `context.push`.
  static String contactDetailsPath(int id) => '$contactDetails/$id';
}
