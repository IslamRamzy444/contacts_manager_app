import 'package:contacts_manager_app/config/di/di.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ContactsViewModel>(
      create: (context) =>
          getIt<ContactsViewModel>()..doIntent(LoadContactsEvent()),
      child: const ContactsView(),
    );
  }
}
