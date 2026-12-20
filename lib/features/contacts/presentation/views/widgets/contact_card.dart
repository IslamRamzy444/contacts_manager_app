import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_avatar.dart';
import 'package:flutter/material.dart';

class ContactCard extends StatelessWidget {
  final UserEntity contact;
  final VoidCallback? onTap;

  const ContactCard({super.key, required this.contact, this.onTap});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final textTheme = Theme.of(context).textTheme;

    final name = contact.fullName.isEmpty
        ? UiConstants.unnamedContact
        : contact.fullName;
    final email = contact.email?.trim() ?? '';
    final phone = contact.phone?.trim() ?? '';

    final borderRadius = BorderRadius.circular(0.04 * width);

    return Material(
      color: AppColors.of(context).surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: AppColors.of(context).borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 0.04 * width,
            vertical: 0.015 * height,
          ),
          child: Row(
            children: [
              ContactAvatar(
                imageUrl: contact.image,
                initials: contact.initials,
                size: 0.14 * width,
              ),
              SizedBox(width: 0.035 * width),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    if (email.isNotEmpty) ...[
                      SizedBox(height: 0.004 * height),
                      _ContactInfoRow(
                        icon: Icons.mail_outline_rounded,
                        text: email,
                      ),
                    ],
                    if (phone.isNotEmpty) ...[
                      SizedBox(height: 0.004 * height),
                      _ContactInfoRow(icon: Icons.phone_outlined, text: phone),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ContactInfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Row(
      children: [
        Icon(icon, size: 0.04 * width, color: AppColors.of(context).textSecondaryColor),
        SizedBox(width: 0.02 * width),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
