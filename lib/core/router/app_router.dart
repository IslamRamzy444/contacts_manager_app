import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/screens/contact_details_screen.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/screens/contacts_screen.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.contacts,
    routes: [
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
