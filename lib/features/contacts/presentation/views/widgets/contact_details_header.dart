import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_avatar.dart';
import 'package:flutter/material.dart';

class ContactDetailsHeader extends StatelessWidget {
  final String name;
  final String subtitle;
  final String? imageUrl;
  final String initials;

  const ContactDetailsHeader({
    super.key,
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    required this.initials,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        ContactAvatar(imageUrl: imageUrl, initials: initials, size: 0.3 * width),
        SizedBox(height: 0.02 * height),
        Text(
          name.isEmpty ? UiConstants.unnamedContact : name,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall,
        ),
        if (subtitle.isNotEmpty) ...[
          SizedBox(height: 0.005 * height),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
