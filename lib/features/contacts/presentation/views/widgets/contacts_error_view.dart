import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// Full-screen error with a retry button. A missing connection gets its own
/// wording (this is what a first launch offline with an empty cache shows).
class ContactsErrorView extends StatelessWidget {
  final bool isNetworkError;
  final String message;
  final VoidCallback onRetry;

  const ContactsErrorView({
    super.key,
    required this.isNetworkError,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 0.08 * width),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(0.05 * width),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isNetworkError
                    ? AppColors.of(context).primaryLightColor
                    : AppColors.of(context).errorLightColor,
              ),
              child: Icon(
                isNetworkError
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                size: 0.12 * width,
                color: isNetworkError
                    ? AppColors.of(context).primaryColor
                    : AppColors.of(context).errorColor,
              ),
            ),
            SizedBox(height: 0.03 * height),
            Text(
              isNetworkError
                  ? UiConstants.noConnectionTitle
                  : UiConstants.genericErrorTitle,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
            SizedBox(height: 0.01 * height),
            Text(
              isNetworkError ? UiConstants.noConnectionMessage : message,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
            SizedBox(height: 0.03 * height),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text(UiConstants.retry),
            ),
          ],
        ),
      ),
    );
  }
}
