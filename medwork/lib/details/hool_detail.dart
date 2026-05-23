import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';
import 'ajil_detail.dart';

class HoolDetailScreen extends StatefulWidget {
  final List<Task> tasks;
  final int userId;
  final DateTime selectedDate;

  const HoolDetailScreen({
    super.key,
    required this.tasks,
    required this.userId,
    required this.selectedDate,
  });

  @override
  State<HoolDetailScreen> createState() => _HoolDetailScreenState();
}

class _HoolDetailScreenState extends State<HoolDetailScreen> {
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
      return t.category == "Хоол" &&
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
        const SnackBar(content: Text("Тухайн өдөрт идсэн гэж тэмдэглэлээ")),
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
        const SnackBar(content: Text("Тухайн өдрийн хоолыг устгалаа")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CategoryDetailScaffold(
      title: "Хоол",
      subtitle: "Хоолны хуваарь",
      icon: Icons.restaurant_rounded,
      iconColor: const Color(0xFFF7B34D),
      emptyText: "Хоолны хуваарь алга",
      tasks: tasks,
      reminderText: _reminderText,
      isDoneForDate: _isDoneForDate,
      doneText: "Идсэн",
      pendingText: "Идээгүй",
      completeButtonText: "Идсэн",
      onComplete: _complete,
      onDelete: _delete,
    );
  }
}