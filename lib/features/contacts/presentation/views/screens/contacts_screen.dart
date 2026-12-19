import 'package:contacts_manager_app/config/di/di.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_events.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/contacts_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/view_model/sync_status_view_model.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/widgets/contacts_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ContactsViewModel>(
          create: (context) =>
              getIt<ContactsViewModel>()..doIntent(LoadContactsEvent()),
        ),
        BlocProvider<SyncStatusViewModel>(
          create: (context) => getIt<SyncStatusViewModel>(),
        ),
      ],
      child: const ContactsView(),
    );
  }
}
