import 'package:contacts_manager_app/config/di/di.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contact_details_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contact_details_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ContactDetailsScreen extends StatelessWidget {
  final int contactId;

  const ContactDetailsScreen({super.key, required this.contactId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ContactDetailsViewModel>(
      create: (context) =>
          getIt<ContactDetailsViewModel>()
            ..doIntent(LoadContactDetailsEvent(contactId)),
      child: ContactDetailsView(contactId: contactId),
    );
  }
}
