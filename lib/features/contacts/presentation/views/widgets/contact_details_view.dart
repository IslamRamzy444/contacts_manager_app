import 'package:go_router/go_router.dart';
import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/confirm_delete_dialog.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_states.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_details_content.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The details page. Expects a [ContactDetailsViewModel] above it in the tree
/// (provided by `ContactDetailsScreen`, or by a test).
class ContactDetailsView extends StatelessWidget {
  final int contactId;

  const ContactDetailsView({super.key, required this.contactId});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContactDetailsViewModel, ContactDetailsStates>(
      listenWhen: (previous, current) =>
          previous.isDeleted != current.isDeleted ||
          previous.deleteFailureCount != current.deleteFailureCount,
      listener: (context, state) {
        if (state.isDeleted) {
          // Hands the id back so the list can drop the row immediately.
          Navigator.of(context).pop(contactId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(UiConstants.deleteFailed)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            UiConstants.contactDetailsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          actions: [
            BlocBuilder<ContactDetailsViewModel, ContactDetailsStates>(builder: (context, state) {
              final contact = state.detailsState.data;
              if (contact == null) return const SizedBox.shrink();
              return IconButton(tooltip: UiConstants.editContactTooltip, icon: const Icon(Icons.edit_outlined), onPressed: state.isDeleting ? null : () async {
                final result = await context.push<UserEntity>(AppRoutes.editContact, extra: contact);
                if (context.mounted && result != null) context.read<ContactDetailsViewModel>().doIntent(LoadContactDetailsEvent(contactId));
              });
            }),
            BlocBuilder<ContactDetailsViewModel, ContactDetailsStates>(
              builder: (context, state) {
                final contact = state.detailsState.data;
                if (contact == null) return const SizedBox.shrink();
                return IconButton(
                  tooltip: UiConstants.deleteContactTooltip,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: state.isDeleting
                      ? null
                      : () => _confirmAndDelete(context, contact),
                );
              },
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<ContactDetailsViewModel, ContactDetailsStates>(
            builder: (context, state) {
              final details = state.detailsState;
              if (details.isLoading == true) {
                return const Center(child: CircularProgressIndicator());
              }
              final contact = details.data;
              if (contact == null) {
                return ContactsErrorView(
                  isNetworkError: state.isNetworkError,
                  message: details.errorMessage ?? '',
                  onRetry: () => context
                      .read<ContactDetailsViewModel>()
                      .doIntent(LoadContactDetailsEvent(contactId)),
                );
              }
              return ContactDetailsContent(contact: contact);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    UserEntity contact,
  ) async {
    final viewModel = context.read<ContactDetailsViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDeleteDialog(
        contactName: contact.fullName.isEmpty
            ? UiConstants.unnamedContact
            : contact.fullName,
      ),
    );
    if (confirmed == true) {
      viewModel.doIntent(DeleteContactDetailsEvent());
    }
  }
}
