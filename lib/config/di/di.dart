import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'di.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init', // default
  preferRelativeImports: true, // default
  asExtension: true, // default
)
// Async because the Hive boxes are opened with @preResolve in AppModule.
Future<void> configureDependencies() async {
  await getIt.init();
}
