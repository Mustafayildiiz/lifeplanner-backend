import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class BildirimServisi {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> baslat() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
      },
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> bildirimPlanla({
    required int id,
    required String baslik,
    required String icerik,
    required DateTime tarih,
  }) async {
    try {
      final tz.TZDateTime planlananTarih = tz.TZDateTime.from(tarih, tz.local);

      await _notificationsPlugin.zonedSchedule(
        id,
        baslik,
        icerik,
        planlananTarih,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'hatirlatma_kanali_id',
            'Hatırlatmalar',
            channelDescription: 'Kullanıcı hatırlatmaları için kanal',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
      print("Bildirim Kuruldu: $tarih");
    } catch (e) {
      print("Bildirim Hatası: $e");
    }
  }
}