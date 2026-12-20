import 'package:flutter/widgets.dart';

/// One labelled value of the details page. A blank [value] means "this
/// contact does not have it" and the row is not shown.
class ContactDetailItem {
  final IconData icon;
  final String label;
  final String? value;

  const ContactDetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  bool get hasValue => value != null && value!.trim().isNotEmpty;
}
