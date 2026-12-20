import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// Thin strip under the search bar: a progress line while the saved list is
/// being synced in the background, or a notice when the last sync failed.
class ContactsStatusBar extends StatelessWidget {
  final bool isRefreshing;
  final bool syncFailed;

  const ContactsStatusBar({
    super.key,
    required this.isRefreshing,
    required this.syncFailed,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;

    if (isRefreshing) {
      return const LinearProgressIndicator();
    }
    if (!syncFailed) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: 0.04 * width,
        vertical: 0.005 * height,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 0.03 * width,
        vertical: 0.012 * height,
      ),
      decoration: BoxDecoration(
        color: AppColors.of(context).warningLightColor,
        borderRadius: BorderRadius.circular(0.03 * width),
        border: Border.all(color: AppColors.of(context).warningBorderColor),
      ),
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: 0.05 * width,
            color: AppColors.of(context).warningColor,
          ),
          SizedBox(width: 0.025 * width),
          Expanded(
            child: Text(
              UiConstants.syncFailedBanner,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.of(context).warningColor),
            ),
          ),
        ],
      ),
    );
  }
}
