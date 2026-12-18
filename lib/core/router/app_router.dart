import 'package:contacts_manager_app/core/router/app_routes.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.contacts,
    routes:[]
  );  
}