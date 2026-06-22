import 'package:flutter/foundation.dart';

import '../models/analytics_model.dart';
import '../services/analytics_calculator.dart';
import 'task_provider.dart';

/// Caches analytics and recomputes only when task structure changes.
class AnalyticsProvider extends ChangeNotifier {
  AnalyticsProvider(this._tasks) {
    _tasks.addListener(_invalidateCache);
  }

  final TaskProvider _tasks;
  FocusAnalyticsSnapshot? _cache;
  int _cachedVersion = -1;

  int get dataVersion => _cachedVersion;

  FocusAnalyticsSnapshot get snapshot {
    final version = _tasks.structureVersion;
    if (_cache == null || _cachedVersion != version) {
      _cache = AnalyticsCalculator.compute(
        completed: _tasks.completedTasks,
        activeSessionCount: _tasks.activeTasks.length,
      );
      _cachedVersion = version;
    }
    return _cache!;
  }

  void _invalidateCache() {
    final version = _tasks.structureVersion;
    if (version != _cachedVersion) {
      _cache = null;
      _cachedVersion = version;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _tasks.removeListener(_invalidateCache);
    super.dispose();
  }
}
