import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../main.dart';
import '../services/api_service.dart';

class AddScheduleScreen extends StatefulWidget {
  final int userId;

  const AddScheduleScreen({super.key, required this.userId});

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String category = "Эм";
  bool isLoading = false;

  final List<String> days = const [
    "Даваа",
    "Мягмар",
    "Лхагва",
    "Пүрэв",
    "Баасан",
    "Бямба",
    "Ням",
  ];

  final Set<String> selectedDays = {};
  final List<TimeOfDay> selectedTimes = [
    const TimeOfDay(hour: 8, minute: 0),
  ];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  String _shortDay(String day) {
    switch (day) {
      case "Даваа":
        return "Да";
      case "Мягмар":
        return "Мя";
      case "Лхагва":
        return "Лх";
      case "Пүрэв":
        return "Пү";
      case "Баасан":
        return "Ба";
      case "Бямба":
        return "Бя";
      case "Ням":
        return "Ня";
      default:
        return "";
    }
  }

  int _weekdayFromMongolian(String day) {
    switch (day) {
      case "Даваа":
        return DateTime.monday;
      case "Мягмар":
        return DateTime.tuesday;
      case "Лхагва":
        return DateTime.wednesday;
      case "Пүрэв":
        return DateTime.thursday;
      case "Баасан":
        return DateTime.friday;
      case "Бямба":
        return DateTime.saturday;
      case "Ням":
        return DateTime.sunday;
      default:
        return DateTime.monday;
    }
  }

  tz.TZDateTime _nextInstance(int weekday, TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }

  Future<void> _pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTimes[index],
    );

    if (picked != null) {
      setState(() {
        selectedTimes[index] = picked;
      });
    }
  }

  void _addTime() {
    setState(() {
      selectedTimes.add(const TimeOfDay(hour: 12, minute: 0));
    });
  }

  void _removeTime(int index) {
    if (selectedTimes.length == 1) return;
    setState(() {
      selectedTimes.removeAt(index);
    });
  }

  Future<void> _scheduleNotification(
    int notificationId,
    String title,
    String category,
    String day,
    TimeOfDay time,
  ) async {
    try {
      final weekday = _weekdayFromMongolian(day);
      final scheduledDate = _nextInstance(weekday, time);

      await notificationsPlugin.zonedSchedule(
        
        notificationId,
        '$category сануулга',
        '$title - $day ${time.format(context)}',
        scheduledDate,
        const NotificationDetails(
              android: AndroidNotificationDetails(
                'health_reminder_channel_v2',
                'Health Reminders',

                channelDescription: 'Эм, хоол, ажлын сануулга',

                importance: Importance.max,
                priority: Priority.high,

                playSound: true,

                sound: RawResourceAndroidNotificationSound('alarm'),
              ),
            ),
            payload: '$category|$title|$day ${time.format(context)}',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
      debugPrint("SCHEDULED: $title | $day | ${time.format(context)} | $scheduledDate");

        if (mounted) {
          _snack("Notification тохирлоо: $day ${time.format(context)}");
        }
    } catch (e) {
      debugPrint("Schedule error: $e");
    }
  }

  Future<void> _save() async {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty) {
      _snack("Нэр оруулна уу");
      return;
    }

    if (selectedDays.isEmpty) {
      _snack("Дор хаяж нэг өдөр сонгоно уу");
      return;
    }

    setState(() => isLoading = true);

    final reminders = <Map<String, dynamic>>[];

    for (final day in selectedDays) {
      for (final time in selectedTimes) {
        reminders.add({
          "day_of_week": day,
          "time":
              "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00",
        });
      }
    }

    final created = await ApiService.addTask({
      "user": widget.userId,
      "title": title,
      "description": description,
      "category": category,
      "reminders": reminders,
      "is_done": false,
    });

    if (!mounted) return;

    if (created != null) {
      final seed = created["id"] ?? DateTime.now().millisecondsSinceEpoch;
      int index = 0;

      for (final day in selectedDays) {
        for (final time in selectedTimes) {
          await _scheduleNotification(
            seed * 100 + index,
            title,
            category,
            day,
            time,
          );
          index++;
        }
      }

      setState(() => isLoading = false);
      Navigator.pop(context, true);
    } else {
      setState(() => isLoading = false);
      _snack("Хадгалах үед алдаа гарлаа");
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  IconData _categoryIcon(String cat) {
    if (cat == "Эм") return Icons.medication_rounded;
    if (cat == "Хоол") return Icons.restaurant_rounded;
    return Icons.work_rounded;
  }

  Color _categoryColor(String cat) {
    if (cat == "Эм") return const Color(0xFF9DD7EA);
    if (cat == "Хоол") return const Color(0xFFF7B34D);
    return const Color(0xFF9AD67D);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03040A),
      body: SafeArea(
        child: Column(
          children: [
            _TopHeader(onBack: () => Navigator.pop(context)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle("Төрөл"),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _CategoryChip(
                          title: "Эм",
                          icon: Icons.medication_rounded,
                          selected: category == "Эм",
                          color: const Color(0xFF9DD7EA),
                          onTap: () => setState(() => category = "Эм"),
                        ),
                        const SizedBox(width: 10),
                        _CategoryChip(
                          title: "Хоол",
                          icon: Icons.restaurant_rounded,
                          selected: category == "Хоол",
                          color: const Color(0xFFF7B34D),
                          onTap: () => setState(() => category = "Хоол"),
                        ),
                        const SizedBox(width: 10),
                        _CategoryChip(
                          title: "Ажил",
                          icon: Icons.work_rounded,
                          selected: category == "Ажил",
                          color: const Color(0xFF9AD67D),
                          onTap: () => setState(() => category = "Ажил"),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),
                    _SectionTitle("Мэдээлэл"),
                    const SizedBox(height: 12),
                    _InputCard(
                      child: TextField(
                        controller: titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Нэр оруулах",
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InputCard(
                      child: TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Тайлбар",
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),
                    _SectionTitle("Өдрүүд"),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: days.map((day) {
                        final selected = selectedDays.contains(day);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selected
                                  ? selectedDays.remove(day)
                                  : selectedDays.add(day);
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF171720),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : Colors.white10,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _shortDay(day),
                                style: TextStyle(
                                  color:
                                      selected ? Colors.black : Colors.white54,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _SectionTitle("Цагууд"),
                        TextButton.icon(
                          onPressed: _addTime,
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text(
                            "Цаг нэмэх",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(selectedTimes.length, (index) {
                      final time = selectedTimes[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TimeCard(
                          time: time.format(context),
                          onTap: () => _pickTime(index),
                          onDelete: () => _removeTime(index),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: FloatingActionButton.extended(
          backgroundColor: _categoryColor(category),
          onPressed: isLoading ? null : _save,
          icon: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(_categoryIcon(category), color: Colors.white),
          label: Text(
            isLoading ? "Хадгалж байна" : "Хадгалах",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _TopHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF90D0EF),
            Color(0xFFC2E4F3),
            Color(0xFFF2BE9A),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _SmallMountainPainter())),
          Positioned(
            left: 16,
            top: 18,
            child: IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
              ),
            ),
          ),
          const Positioned(
            left: 26,
            bottom: 36,
            child: Text(
              "Хуваарь нэмэх",
              style: TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.title,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          height: 92,
          decoration: BoxDecoration(
            color: selected ? color : const Color(0xFF171720),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  final Widget child;

  const _InputCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF171720),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: child,
    );
  }
}

class _TimeCard extends StatelessWidget {
  final String time;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _TimeCard({
    required this.time,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF171720),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule_rounded, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              time,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            onPressed: onTap,
            icon: const Icon(Icons.edit_rounded, color: Colors.white54),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded,
                color: Colors.redAccent),
          ),
        ],
      ),
    );
  }
}

class _SmallMountainPainter extends CustomPainter {
  const _SmallMountainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sunPaint = Paint()
      ..color = Colors.white.withOpacity(0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);

    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.35),
      34,
      sunPaint,
    );

    final p1 = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.18, size.height * 0.50)
      ..lineTo(size.width * 0.38, size.height * 0.76)
      ..lineTo(size.width * 0.60, size.height * 0.52)
      ..lineTo(size.width, size.height * 0.76)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      p1,
      Paint()..color = const Color(0xFFC87878).withOpacity(0.88),
    );

    final ground = Path()
      ..moveTo(0, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.72,
        size.width * 0.58,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.96,
        size.width,
        size.height * 0.84,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(ground, Paint()..color = const Color(0xFF03040A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}