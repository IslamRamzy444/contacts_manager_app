import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:contacts_manager_app/features/contacts/presentation/views/screens/contacts_screen.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.contacts,
    routes:[
      GoRoute(
        name: AppRoutes.contacts,
        path: AppRoutes.contacts,
        builder: (context, state) => const ContactsScreen(),
      )
    ]
  );  
}