import 'package:contacts_manager_app/core/constants/ui_constants.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          UiConstants.contactDetailsTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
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
                onRetry: () => context.read<ContactDetailsViewModel>().doIntent(
                  LoadContactDetailsEvent(contactId),
                ),
              );
            }
            return ContactDetailsContent(contact: contact);
          },
        ),
      ),
    );
  }
}
