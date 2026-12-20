import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// Shows changes that are waiting for the server, or (more urgent) that gave
/// up, with a retry button. Hidden when there is nothing to report.
class SyncStatusBanner extends StatelessWidget {
  final int pendingCount;
  final int failedCount;
  final VoidCallback onRetry;

  const SyncStatusBanner({
    super.key,
    required this.pendingCount,
    required this.failedCount,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (pendingCount == 0 && failedCount == 0) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final hasFailures = failedCount > 0;
    final foreground = hasFailures
        ? AppColors.of(context).errorColor
        : AppColors.of(context).primaryColor;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: 0.04 * width,
        vertical: 0.005 * height,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 0.03 * width,
        vertical: 0.006 * height,
      ),
      decoration: BoxDecoration(
        color: hasFailures
            ? AppColors.of(context).errorLightColor
            : AppColors.of(context).primaryLightColor,
        borderRadius: BorderRadius.circular(0.03 * width),
      ),
      child: Row(
        children: [
          Icon(
            hasFailures ? Icons.sync_problem_rounded : Icons.sync_rounded,
            size: 0.05 * width,
            color: foreground,
          ),
          SizedBox(width: 0.025 * width),
          Expanded(
            child: Text(
              hasFailures
                  ? UiConstants.failedChanges(failedCount)
                  : UiConstants.pendingChanges(pendingCount),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: foreground),
            ),
          ),
          if (hasFailures)
            TextButton(
              onPressed: onRetry,
              child: const Text(UiConstants.retry),
            ),
        ],
      ),
    );
  }
}
