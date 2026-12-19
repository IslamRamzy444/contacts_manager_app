import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:flutter/material.dart';

class ContactsListFooter extends StatelessWidget {
  final bool isLoadingMore;
  final String? errorMessage;
  final VoidCallback onRetry;

  const ContactsListFooter({
    super.key,
    required this.isLoadingMore,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;

    if (isLoadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 0.02 * height),
        child: Center(
          child: SizedBox(
            width: 0.07 * width,
            height: 0.07 * width,
            child: const CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.01 * height),
      child: Column(
        children: [
          Text(
            UiConstants.loadMoreFailed,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          TextButton(onPressed: onRetry, child: const Text(UiConstants.retry)),
        ],
      ),
    );
  }
}
