import 'package:contacts_manager_app/config/di/di.dart';
import 'package:contacts_manager_app/core/router/app_router.dart';
import 'package:contacts_manager_app/core/sync/sync_coordinator.dart';
import 'package:contacts_manager_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:contacts_manager_app/core/providers/theme_view_model.dart';
import 'package:contacts_manager_app/core/constants/hive_boxes.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await configureDependencies();
  getIt<SyncCoordinator>().start();
  final settings = await Hive.openBox<String>(HiveBoxes.settings);
  runApp(BlocProvider(
    create: (_) => ThemeViewModel(settings),
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeViewModel, ThemeMode>(
      builder: (context, mode) => MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: mode,
      ),
    );
  }
}
