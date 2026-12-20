import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_detail_item.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_detail_row.dart';
import 'package:flutter/material.dart';

/// A titled card of [ContactDetailItem]s. Items without a value are dropped;
/// when none are left the whole section is hidden.
class ContactDetailsSection extends StatelessWidget {
  final String title;
  final List<ContactDetailItem> items;

  const ContactDetailsSection({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final visibleItems = items.where((item) => item.hasValue).toList();
    if (visibleItems.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;

    return Padding(
      padding: EdgeInsets.only(bottom: 0.02 * height),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 0.04 * width,
          vertical: 0.015 * height,
        ),
        decoration: BoxDecoration(
          color: AppColors.of(context).surfaceColor,
          borderRadius: BorderRadius.circular(0.04 * width),
          border: Border.all(color: AppColors.of(context).borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            SizedBox(height: 0.01 * height),
            for (final item in visibleItems) ContactDetailRow(item: item),
          ],
        ),
      ),
    );
  }
}
