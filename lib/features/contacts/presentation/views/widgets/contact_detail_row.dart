import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_detail_item.dart';
import 'package:flutter/material.dart';

class ContactDetailRow extends StatelessWidget {
  final ContactDetailItem item;

  const ContactDetailRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.008 * height),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            item.icon,
            size: 0.055 * width,
            color: AppColors.of(context).textSecondaryColor,
          ),
          SizedBox(width: 0.035 * width),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label, style: textTheme.bodySmall),
                // Values wrap instead of being cut off: an address or a long
                // e-mail must stay readable.
                Text(item.value!.trim(), style: textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
