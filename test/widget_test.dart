import 'dart:io';
import 'package:contacts_manager_app/core/providers/theme_view_model.dart';
import 'package:contacts_manager_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory directory;
  late Box<String> settings;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('theme_test');
    Hive.init(directory.path);
    settings = await Hive.openBox<String>('settings');
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });
  test('defaults to light and restores dark after reopening Hive', () async {
    final model = ThemeViewModel(settings);
    expect(model.state, ThemeMode.light);
    expect(await model.toggleTheme(), isTrue);
    expect(model.state, ThemeMode.dark);
    await model.close();
    await settings.close();
    settings = await Hive.openBox<String>('settings');
    final restored = ThemeViewModel(settings);
    expect(restored.state, ThemeMode.dark);
    expect(await restored.toggleTheme(), isTrue);
    expect(restored.state, ThemeMode.light);
    await restored.close();
  });
  testWidgets('root theme follows Cubit state', (tester) async {
    final model = ThemeViewModel(settings);
    await tester.pumpWidget(BlocProvider.value(
      value: model,
      child: BlocBuilder<ThemeViewModel, ThemeMode>(
        builder: (context, mode) => MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          home: const Scaffold(body: Text('Theme probe')),
        ),
      ),
    ));
    expect(Theme.of(tester.element(find.text('Theme probe'))).brightness, Brightness.light);
    await tester.runAsync(() async { await model.toggleTheme(); });
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('Theme probe'))).brightness, Brightness.dark);
    await tester.pumpWidget(const SizedBox.shrink());
    await model.close();
  });
}
