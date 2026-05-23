import 'package:flutter/material.dart';
import 'dart:async';

import '../models/task.dart';
import '../services/api_service.dart';
import '../details/ajil_detail.dart';
import '../details/em_detail.dart';
import '../details/hool_detail.dart';
import 'schedule_screen.dart';
import 'profile_screen.dart';
import 'all_tasks_screen.dart';

class HomeScreen extends StatefulWidget {
  final int userId;

  const HomeScreen({super.key, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime selectedDate;
  List<Task> tasks = [];
  bool isLoading = true;

  Timer? _clockTimer;
  DateTime nowTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        nowTime = DateTime.now();
      });
    });

    loadTasks();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> loadTasks() async {
    setState(() => isLoading = true);

    final data = await ApiService.getTasks(widget.userId);

    if (!mounted) return;

    setState(() {
      tasks = data;
      isLoading = false;
    });
  }

  // Бүх энгийн дэлгэц рүү гоё slide + fade animation
  Future<T?> _go<T>(Widget page) {
    return Navigator.of(context).push<T>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, animation, secondaryAnimation) => page,
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.16, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  // + button дээр дарахад доороосоо томорч гарч ирнэ
  Future<T?> _openFromFab<T>(Widget page) {
    return Navigator.of(context).push<T>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 480),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, animation, secondaryAnimation) => page,
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeInCubic,
          );

          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.08,
                end: 1.0,
              ).animate(curved),
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          );
        },
      ),
    );
  }

  List<DateTime> get weekDates {
    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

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

  String _shortMnDay(DateTime date) {
    switch (date.weekday) {
      case 1:
        return "Да";
      case 2:
        return "Мя";
      case 3:
        return "Лх";
      case 4:
        return "Пү";
      case 5:
        return "Ба";
      case 6:
        return "Бя";
      case 7:
        return "Ня";
      default:
        return "";
    }
  }

  List<Task> get filteredTasks {
    final day = _mnDay(selectedDate);

    return tasks.where((task) {
      return task.reminders.any((r) => r.dayOfWeek == day);
    }).toList();
  }

  List<Task> _categoryTasks(String category) {
    return filteredTasks.where((task) => task.category == category).toList();
  }

  int _categoryCount(String category) {
    return _categoryTasks(category).length;
  }

  void _openCategory(String category) async {
    final list = _categoryTasks(category);

    if (category == "Эм") {
      await _go(
        EmDetailScreen(
            tasks: list,
            userId: widget.userId,
            selectedDate: selectedDate,
          )
      );
    } else if (category == "Хоол") {
      await _go(
        HoolDetailScreen(
          tasks: list,
          userId: widget.userId,
          selectedDate: selectedDate,
        )
      );
    } else {
      await _go(
        AjilDetailScreen(
            tasks: list,
            userId: widget.userId,
            selectedDate: selectedDate,
          )
      );
    }

    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03040A),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(
              nowTime: nowTime,
              onList: () {
                _go(
                  AllTasksScreen(
                    tasks: tasks,
                    selectedDate: selectedDate,
                  ),
                );
              },
              onProfile: () {
                _go(ProfileScreen(userId: widget.userId));
              },
            ),

            _WeekSlider(
              dates: weekDates,
              selectedDate: selectedDate,
              shortDay: _shortMnDay,
              onSelect: (date) {
                setState(() => selectedDate = date);
              },
            ),

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
                      child: Column(
                        children: [
                          _CategoryCard(
                            title: "Эм",
                            subtitle: "Таны эмийн хуваарь",
                            count: _categoryCount("Эм"),
                            icon: Icons.medication_rounded,
                            iconBg: const Color(0xFF9DD7EA),
                            onTap: () => _openCategory("Эм"),
                          ),
                          const SizedBox(height: 14),
                          _CategoryCard(
                            title: "Хоол",
                            subtitle: "Хоолны хуваарь",
                            count: _categoryCount("Хоол"),
                            icon: Icons.restaurant_rounded,
                            iconBg: const Color(0xFFF7B34D),
                            onTap: () => _openCategory("Хоол"),
                          ),
                          const SizedBox(height: 14),
                          _CategoryCard(
                            title: "Ажил",
                            subtitle: "Ажлын төлөвлөгөө",
                            count: _categoryCount("Ажил"),
                            icon: Icons.work_rounded,
                            iconBg: const Color(0xFF9AD67D),
                            onTap: () => _openCategory("Ажил"),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),

      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: FloatingActionButton(
          backgroundColor: const Color(0xFF24242D),
          shape: const CircleBorder(),
          onPressed: () async {
            await _openFromFab(
              AddScheduleScreen(userId: widget.userId),
            );

            loadTasks();
          },
          child: const Icon(Icons.add, color: Colors.white, size: 34),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final DateTime nowTime;
  final VoidCallback onList;
  final VoidCallback onProfile;

  const _Header({
    required this.nowTime,
    required this.onList,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF6FAFD6),
            Color(0xFF9ED0E8),
            Color(0xFFB8DCEB),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _MountainPainter()),
          ),

          Positioned(
            left: 26,
            top: 28,
            child: Text(
              "${nowTime.hour.toString().padLeft(2, '0')}:${nowTime.minute.toString().padLeft(2, '0')}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const Positioned(
            left: 26,
            top: 96,
            child: Text(
              "Today",
              style: TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          Positioned(
            right: 86,
            top: 88,
            child: _CircleHeaderButton(
              icon: Icons.list_alt_rounded,
              onTap: onList,
            ),
          ),

          Positioned(
            right: 28,
            top: 88,
            child: _CircleHeaderButton(
              icon: Icons.person_rounded,
              onTap: onProfile,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleHeaderButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleHeaderButton({
    required this.icon,
    required this.onTap,
  });

  @override
  State<_CircleHeaderButton> createState() => _CircleHeaderButtonState();
}

class _CircleHeaderButtonState extends State<_CircleHeaderButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => pressed = true),
      onTapCancel: () => setState(() => pressed = false),
      onTapUp: (_) {
        setState(() => pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: pressed ? 0.86 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.16),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            widget.icon,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),
    );
  }
}

class _WeekSlider extends StatelessWidget {
  final List<DateTime> dates;
  final DateTime selectedDate;
  final String Function(DateTime) shortDay;
  final ValueChanged<DateTime> onSelect;

  const _WeekSlider({
    required this.dates,
    required this.selectedDate,
    required this.shortDay,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -6),
      child: SizedBox(
        height: 76,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: dates.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final date = dates[i];

            final selected = date.year == selectedDate.year &&
                date.month == selectedDate.month &&
                date.day == selectedDate.day;

            return GestureDetector(
              onTap: () => onSelect(date),
              child: Container(
                 width: 64,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : const Color(0xFF080810),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? Colors.white : const Color(0xFF2C2C35),
                    width: 3,
                  ),
                    boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.18),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : [],
                    ),
                child: Center(
                  child: Text(
                    shortDay(date),
                    style: TextStyle(
                      color: selected ? Colors.black : Colors.white38,
                      fontSize: selected ? 23 : 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final int count;
  final IconData icon;
  final Color iconBg;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.icon,
    required this.iconBg,
    required this.onTap,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => pressed = true),
      onTapCancel: () => setState(() => pressed = false),
      onTapUp: (_) {
        setState(() => pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: pressed ? const Color(0xFF20202A) : const Color(0xFF171720),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.22),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: pressed ? 62 : 66,
                height: pressed ? 62 : 66,
                decoration: BoxDecoration(
                  color: widget.iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(widget.icon, color: Colors.white, size: 34),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                "${widget.count}",
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white54,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MountainPainter extends CustomPainter {
  const _MountainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.75),
          Colors.white.withOpacity(0.05),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.72, size.height * 0.28),
          radius: 70,
        ),
      );

    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.28),
      70,
      sunPaint,
    );

    final farMountains = Path()
      ..moveTo(0, size.height * 0.58)
      ..lineTo(size.width * 0.18, size.height * 0.34)
      ..lineTo(size.width * 0.36, size.height * 0.58)
      ..lineTo(size.width * 0.55, size.height * 0.40)
      ..lineTo(size.width * 0.72, size.height * 0.62)
      ..lineTo(size.width, size.height * 0.44)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      farMountains,
      Paint()..color = const Color(0xFFD98C8C),
    );

    final midMountains = Path()
      ..moveTo(0, size.height * 0.67)
      ..lineTo(size.width * 0.24, size.height * 0.48)
      ..lineTo(size.width * 0.43, size.height * 0.66)
      ..lineTo(size.width * 0.58, size.height * 0.52)
      ..lineTo(size.width * 0.78, size.height * 0.72)
      ..lineTo(size.width, size.height * 0.60)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      midMountains,
      Paint()..color = const Color(0xFF8D5260),
    );

    final frontMountains = Path()
      ..moveTo(0, size.height * 0.74)
      ..lineTo(size.width * 0.22, size.height * 0.60)
      ..lineTo(size.width * 0.38, size.height * 0.73)
      ..lineTo(size.width * 0.52, size.height * 0.58)
      ..lineTo(size.width * 0.72, size.height * 0.78)
      ..lineTo(size.width, size.height * 0.68)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      frontMountains,
      Paint()..color = const Color(0xFF513543),
    );

    final ground = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.68,
        size.width * 0.55,
        size.height * 0.76,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.84,
        size.width,
        size.height * 0.73,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      ground,
      Paint()..color = const Color(0xFF03040A),
    );

    for (double x = 50; x < size.width * 0.55; x += 17) {
      final baseY = size.height * 0.77;
      final treeHeight = 38 + (x % 3) * 4;

      final trunkPaint = Paint()
        ..color = Colors.black.withOpacity(0.85)
        ..strokeWidth = 3;

      canvas.drawLine(
        Offset(x, baseY),
        Offset(x, baseY - treeHeight),
        trunkPaint,
      );

      final leafPaint = Paint()..color = Colors.black.withOpacity(0.88);

      canvas.drawCircle(
        Offset(x, baseY - treeHeight),
        8,
        leafPaint,
      );
      canvas.drawCircle(
        Offset(x - 5, baseY - treeHeight + 5),
        7,
        leafPaint,
      );
      canvas.drawCircle(
        Offset(x + 5, baseY - treeHeight + 5),
        7,
        leafPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}