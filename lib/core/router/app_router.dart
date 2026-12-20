import 'package:contacts_manager_app/features/contacts/domain/entities/user_entity.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/screens/contact_form_screen.dart';
import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/screens/contact_details_screen.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/screens/contacts_screen.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.contacts,
    routes: [
      GoRoute(path: AppRoutes.createContact, builder: (_, _) => const ContactFormScreen()),
      GoRoute(path: AppRoutes.editContact, redirect: (_, state) => state.extra is UserEntity ? null : AppRoutes.contacts, builder: (_, state) => ContactFormScreen(contact: state.extra as UserEntity)),
      GoRoute(
        name: AppRoutes.contacts,
        path: AppRoutes.contacts,
        builder: (context, state) => const ContactsScreen(),
      ),
      GoRoute(
        name: AppRoutes.contactDetails,
        path: AppRoutes.contactDetailsPattern,
        // A malformed id (e.g. /contact_details/abc) goes back to the list.
        redirect: (context, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
            ? AppRoutes.contacts
            : null,
        builder: (context, state) => ContactDetailsScreen(
          contactId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
}
