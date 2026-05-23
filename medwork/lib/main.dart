import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'screens/alarm_screen.dart';
import 'screens/login_screen.dart';
import 'screens/ui_kit.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> setupTimezone() async {
  tz.initializeTimeZones();

  final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(currentTimeZone));

  debugPrint("LOCAL TIMEZONE: $currentTimeZone");
}

Future<void> initNotifications() async {
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  const settings = InitializationSettings(android: android);

  await notificationsPlugin.initialize(
    settings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
  final payload = response.payload ?? "Сануулга|Цаг боллоо";

  final parts = payload.split('|');

  final title = parts.isNotEmpty ? parts[0] : "Сануулга";
  final body = parts.length > 1 ? parts[1] : "Цаг боллоо";

  navigatorKey.currentState?.push(
    MaterialPageRoute(
      builder: (_) => AlarmScreen(
        title: title,
        body: body,
      ),
    ),
  );
},
  );

  final androidPlugin = notificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  if (androidPlugin != null) {
    final notificationGranted =
        await androidPlugin.requestNotificationsPermission();
    debugPrint("Notification permission granted: $notificationGranted");

    final exactAlarmGranted =
        await androidPlugin.requestExactAlarmsPermission();
    debugPrint("Exact alarm permission granted: $exactAlarmGranted");

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'health_reminder_channel_v2',
      'Health Reminders',
      description: 'Эм, хоол, ажлын сануулга',
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('alarm'),
    );

    await androidPlugin.createNotificationChannel(channel);
    debugPrint("Notification channel created");
  }

  debugPrint("Timezone initialized");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupTimezone();
  await initNotifications();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Health Reminder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: AppColors.navy,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          primary: AppColors.navy,
          secondary: AppColors.yellow,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}