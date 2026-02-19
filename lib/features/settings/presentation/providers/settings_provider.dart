import 'package:flutter/material.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsProvider with ChangeNotifier {
  final SettingsRepository repository;
  SettingsProvider(this.repository);

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Future<void> loadSettings() async {}

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}
