import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';

class AjilDetailScreen extends StatefulWidget {
  final List<Task> tasks;
  final int userId;
  final DateTime selectedDate;

  const AjilDetailScreen({
    super.key,
    required this.tasks,
    required this.userId,
    required this.selectedDate,
  });

  @override
  State<AjilDetailScreen> createState() => _AjilDetailScreenState();
}

class _AjilDetailScreenState extends State<AjilDetailScreen> {
  late List<Task> tasks;

  @override
  void initState() {
    super.initState();
    tasks = List.from(widget.tasks);
  }

  String get dateStr => widget.selectedDate.toIso8601String().split('T')[0];

  String _mnDay(DateTime date) {
    switch (date.weekday) {
      case 1:
        return "Даваа";
      case 2:
        return "Мягмар";
      case 3:
        return "Лхагва";
      case 4:
        return "Пүрэв";
      case 5:
        return "Баасан";
      case 6:
        return "Бямба";
      case 7:
        return "Ням";
      default:
        return "Даваа";
    }
  }

  bool _isDoneForDate(Task task) {
    return task.completions.any((c) => c.date == dateStr && c.isDone);
  }

  TaskReminder? _selectedReminder(Task task) {
    final day = _mnDay(widget.selectedDate);
    try {
      return task.reminders.firstWhere((r) => r.dayOfWeek == day);
    } catch (_) {
      return null;
    }
  }

  List<Task> _filterSelectedDayTasks(List<Task> data) {
    return data.where((t) {
      return t.category == "Ажил" &&
          t.reminders.any(
            (r) => r.dayOfWeek == _mnDay(widget.selectedDate),
          );
    }).toList();
  }

  String _reminderText(Task task) {
    final day = _mnDay(widget.selectedDate);
    final reminders = task.reminders.where((r) => r.dayOfWeek == day).toList();

    if (reminders.isEmpty) return "Хуваарь байхгүй";

    return reminders.map((r) {
      final time = r.time.length >= 5 ? r.time.substring(0, 5) : r.time;
      return "${r.dayOfWeek} $time";
    }).join(" • ");
  }

  Future<void> _complete(Task task) async {
    final ok = await ApiService.toggleCompletion(task.id, dateStr);
    if (!mounted) return;

    if (ok) {
      final data = await ApiService.getTasks(widget.userId);

      setState(() {
        tasks = _filterSelectedDayTasks(data);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Тухайн өдөрт дууссан гэж тэмдэглэлээ")),
      );
    }
  }

  Future<void> _delete(Task task) async {
    final reminder = _selectedReminder(task);

    if (reminder == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Энэ өдөрт хуваарь олдсонгүй")),
      );
      return;
    }

    final ok = await ApiService.deleteReminder(reminder.id);
    if (!mounted) return;

    if (ok) {
      final data = await ApiService.getTasks(widget.userId);

      setState(() {
        tasks = _filterSelectedDayTasks(data);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Тухайн өдрийн ажлыг устгалаа")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CategoryDetailScaffold(
      title: "Ажил",
      subtitle: "Ажлын төлөвлөгөө",
      icon: Icons.work_rounded,
      iconColor: const Color(0xFF9AD67D),
      emptyText: "Ажлын хуваарь алга",
      tasks: tasks,
      reminderText: _reminderText,
      isDoneForDate: _isDoneForDate,
      doneText: "Дууссан",
      pendingText: "Хүлээгдэж буй",
      completeButtonText: "Дуусгах",
      onComplete: _complete,
      onDelete: _delete,
    );
  }
}

class CategoryDetailScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final String emptyText;
  final List<Task> tasks;
  final String Function(Task task) reminderText;
  final bool Function(Task task) isDoneForDate;
  final String doneText;
  final String pendingText;
  final String completeButtonText;
  final Future<void> Function(Task task) onComplete;
  final Future<void> Function(Task task) onDelete;

  const CategoryDetailScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.emptyText,
    required this.tasks,
    required this.reminderText,
    required this.isDoneForDate,
    required this.doneText,
    required this.pendingText,
    required this.completeButtonText,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03040A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF03040A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(title),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF171720),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: iconColor,
                  child: Icon(icon, color: Colors.white, size: 34),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Text(
                      emptyText,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                    itemCount: tasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final done = isDoneForDate(task);

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF171720),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              reminderText(task),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            if (task.description.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                task.description,
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Text(
                              "Төлөв: ${done ? doneText : pendingText}",
                              style: TextStyle(
                                color: done
                                    ? const Color(0xFF7ED957)
                                    : Colors.orangeAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed:
                                        done ? null : () => onComplete(task),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: iconColor,
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor:
                                          const Color(0xFF7ED957),
                                      disabledForegroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: Text(
                                      done
                                          ? "$doneText ✓"
                                          : completeButtonText,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                IconButton(
                                  onPressed: () => onDelete(task),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}