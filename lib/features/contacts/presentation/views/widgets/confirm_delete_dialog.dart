import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// Pops `true` when the user confirms and `false` when they cancel.
class ConfirmDeleteDialog extends StatelessWidget {
  final String contactName;

  const ConfirmDeleteDialog({super.key, required this.contactName});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(UiConstants.deleteDialogTitle),
      content: Text(UiConstants.deleteDialogMessage(contactName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(UiConstants.cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.of(context).errorColor),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(UiConstants.delete),
        ),
      ],
    );
  }
}
