import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';
class AllTasksScreen extends StatelessWidget {
  final List<Task> tasks;
  final DateTime selectedDate;

  const AllTasksScreen({
    super.key,
    required this.tasks,
    required this.selectedDate,
  });

  String get dateStr => selectedDate.toIso8601String().split('T')[0];

  bool _isDoneForDate(Task task) {
    return task.completions.any(
      (c) => c.date == dateStr && c.isDone,
    );
  }

  String _reminderText(Task task) {
    if (task.reminders.isEmpty) return "Хуваарь байхгүй";

    return task.reminders.map((r) {
      final time = r.time.length >= 5 ? r.time.substring(0, 5) : r.time;
      return "${r.dayOfWeek} $time";
    }).join(" • ");
  }

  IconData _icon(String category) {
    if (category == "Эм") return Icons.medication_rounded;
    if (category == "Хоол") return Icons.restaurant_rounded;
    return Icons.work_rounded;
  }

  Color _color(String category) {
    if (category == "Эм") return const Color(0xFF9DD7EA);
    if (category == "Хоол") return const Color(0xFFF7B34D);
    return const Color(0xFF9AD67D);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03040A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF03040A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Бүх бүртгэл"),
      ),
      body: tasks.isEmpty
          ? const Center(
              child: Text(
                "Бүртгэл алга",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final task = tasks[index];
                final done = _isDoneForDate(task);

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF171720),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: _color(task.category),
                        child: Icon(
                          _icon(task.category),
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              task.category,
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _reminderText(task),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
  onPressed: () async {

    final ok = await ApiService.deleteTask(task.id);

    if (ok && context.mounted) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Устгалаа")),
      );

      Navigator.pop(context);
    }
  },
  icon: const Icon(
    Icons.delete_outline_rounded,
    color: Colors.redAccent,
  ),
),
                    ],
                  ),
                );
              },
            ),
    );
  }
}