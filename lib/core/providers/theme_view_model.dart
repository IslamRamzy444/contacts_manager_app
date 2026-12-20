import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

class ThemeViewModel extends Cubit<ThemeMode> {
  static const preferenceKey = 'theme_mode';
  final Box<String> _settings;
  bool _saving = false;

  ThemeViewModel(this._settings)
      : super(_settings.get(preferenceKey) == ThemeMode.dark.name
            ? ThemeMode.dark : ThemeMode.light);

  Future<bool> toggleTheme() async {
    if (_saving || isClosed) return true;
    _saving = true;
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    try {
      await _settings.put(preferenceKey, next.name);
      if (!isClosed) emit(next);
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
    }
  }
}
