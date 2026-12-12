import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class SystemNotify {
  static final FlutterLocalNotificationsPlugin _p =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static int _id = 0;

  static Future<void> init() async {
    if (_ready) return;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _p.initialize(settings);
      final a = _p.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await a?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {}
  }

  static Future<void> show(String title, String body) async {
    if (!_ready) return;
    try {
      const d = NotificationDetails(
        android: AndroidNotificationDetails(
          'vortx_alerts',
          'VORTX alerts',
          channelDescription: 'Payment and wallet alerts',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _p.show(_id++, title, body, d);
    } catch (_) {}
  }
}
