import 'dart:async';

import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider() {
    initialization = _load();
  }

  late final Future<void> initialization;

  bool _isDark = true;
  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> _load() async {
    _isDark = await StorageService.instance.loadDarkMode();
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    if (_isDark == value) return;
    _isDark = value;
    notifyListeners();
    unawaited(StorageService.instance.saveDarkMode(value));
  }

  Future<void> toggle() => setDark(!_isDark);
}
