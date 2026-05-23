class TaskReminder {
  final int id;
  final int task;
  final String dayOfWeek;
  final String time;

  TaskReminder({
    required this.id,
    required this.task,
    required this.dayOfWeek,
    required this.time,
  });

  factory TaskReminder.fromJson(Map<String, dynamic> json) {
    return TaskReminder(
      id: json['id'] ?? 0,
      task: json['task'] ?? 0,
      dayOfWeek: json['day_of_week'] ?? '',
      time: json['time'] ?? '',
    );
  }
}

class TaskCompletion {
  final String date;
  final bool isDone;

  TaskCompletion({
    required this.date,
    required this.isDone,
  });

  factory TaskCompletion.fromJson(Map<String, dynamic> json) {
    return TaskCompletion(
      date: json['date'] ?? '',
      isDone: json['is_done'] ?? false,
    );
  }
}

class Task {
  final int id;
  final int user;
  final String title;
  final String description;
  final String category;
  final List<TaskCompletion> completions;
  final List<TaskReminder> reminders;

  Task({
    required this.id,
    required this.user,
    required this.title,
    required this.description,
    required this.category,
    required this.completions,
    required this.reminders,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? 0,
      user: json['user'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'Ажил',
      completions: (json['completions'] as List<dynamic>? ?? [])
          .map((e) => TaskCompletion.fromJson(e))
          .toList(),
      reminders: (json['reminders'] as List<dynamic>? ?? [])
          .map((e) => TaskReminder.fromJson(e))
          .toList(),
    );
  }
}