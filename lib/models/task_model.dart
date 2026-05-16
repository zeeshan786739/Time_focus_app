enum TaskPriority { low, medium, high }

enum TaskCategory { work, study, health, personal, deepWork }

extension TaskPriorityX on TaskPriority {
  String get label => switch (this) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };
}

extension TaskCategoryX on TaskCategory {
  String get label => switch (this) {
        TaskCategory.work => 'Work',
        TaskCategory.study => 'Study',
        TaskCategory.health => 'Health',
        TaskCategory.personal => 'Personal',
        TaskCategory.deepWork => 'Deep Work',
      };
}

class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.durationSeconds,
    required this.remainingSeconds,
    required this.priority,
    required this.category,
    required this.isRunning,
    this.lastTickAt,
    required this.createdAt,
    this.completionPending = false,
  });

  final String id;
  final String title;
  final String? description;
  final int durationSeconds;
  final int remainingSeconds;
  final TaskPriority priority;
  final TaskCategory category;
  final bool isRunning;
  final DateTime? lastTickAt;
  final DateTime createdAt;
  final bool completionPending;

  double get progress =>
      durationSeconds <= 0 ? 0 : 1 - (remainingSeconds / durationSeconds).clamp(0.0, 1.0);

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    int? durationSeconds,
    int? remainingSeconds,
    TaskPriority? priority,
    TaskCategory? category,
    bool? isRunning,
    DateTime? lastTickAt,
    DateTime? createdAt,
    bool? completionPending,
    bool clearLastTick = false,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isRunning: isRunning ?? this.isRunning,
      lastTickAt: clearLastTick ? null : (lastTickAt ?? this.lastTickAt),
      createdAt: createdAt ?? this.createdAt,
      completionPending: completionPending ?? this.completionPending,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'durationSeconds': durationSeconds,
        'remainingSeconds': remainingSeconds,
        'priority': priority.index,
        'category': category.index,
        'isRunning': isRunning,
        'lastTickAt': lastTickAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'completionPending': completionPending,
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      durationSeconds: json['durationSeconds'] as int,
      remainingSeconds: json['remainingSeconds'] as int,
      priority: TaskPriority.values[(json['priority'] as int).clamp(0, TaskPriority.values.length - 1)],
      category:
          TaskCategory.values[(json['category'] as int).clamp(0, TaskCategory.values.length - 1)],
      isRunning: json['isRunning'] as bool? ?? false,
      lastTickAt:
          json['lastTickAt'] != null ? DateTime.tryParse(json['lastTickAt'] as String) : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completionPending: json['completionPending'] as bool? ?? false,
    );
  }
}

class CompletedTaskRecord {
  const CompletedTaskRecord({
    required this.id,
    required this.title,
    this.description,
    required this.durationSeconds,
    required this.priority,
    required this.category,
    required this.completedAt,
  });

  final String id;
  final String title;
  final String? description;
  final int durationSeconds;
  final TaskPriority priority;
  final TaskCategory category;
  final DateTime completedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'durationSeconds': durationSeconds,
        'priority': priority.index,
        'category': category.index,
        'completedAt': completedAt.toIso8601String(),
      };

  factory CompletedTaskRecord.fromJson(Map<String, dynamic> json) {
    return CompletedTaskRecord(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      durationSeconds: json['durationSeconds'] as int,
      priority: TaskPriority.values[(json['priority'] as int).clamp(0, TaskPriority.values.length - 1)],
      category:
          TaskCategory.values[(json['category'] as int).clamp(0, TaskCategory.values.length - 1)],
      completedAt: DateTime.parse(json['completedAt'] as String),
    );
  }
}
