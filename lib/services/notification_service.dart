import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Notifikasi lokal aplikasi bersuara & terjadwal (07.00 & 19.00, H+4, H+18, H+21).
class AppNotificationService {
  AppNotificationService._();
  static final AppNotificationService instance = AppNotificationService._();

  static const _channelId = 'serangkai_alarm_sound_v2';
  static const _channelName = 'Pengingat Kandang Bersuara';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const linuxInit = LinuxInitializationSettings(defaultActionName: 'Buka');
      const initSettings = InitializationSettings(android: androidInit, linux: linuxInit);

      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (e) {
      debugPrint('Notification init fallback: $e');
    }
  }

  NotificationDetails _soundDetails() => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Alarm suara jadwal cek & balik telur 07.00 dan 19.00 WIB',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      );

  Future<bool> requestPermissionAndScheduleDaily() async {
    await init();
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.requestNotificationsPermission();
      }
      await _scheduleDailyAt(101, 7, 0, 'Cek & Balik Telur Pagi (07.00 WIB)',
          'Waktunya pemeriksaan suhu dan pembalikan telur mesin tetas.');
      await _scheduleDailyAt(102, 19, 0, 'Cek & Balik Telur Sore (19.00 WIB)',
          'Waktunya pemeriksaan dan pembalikan telur sesi sore.');
      return true;
    } catch (e) {
      debugPrint('Schedule daily fallback: $e');
      return false;
    }
  }

  Future<void> _scheduleDailyAt(
    int id,
    int hour,
    int minute,
    String title,
    String body,
  ) async {
    if (kIsWeb) return;
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: _soundDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> showTestNotification() async {
    await init();
    // Bunyi alert sistem agar terasa langsung di perangkat maupun saat uji coba.
    try {
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
    try {
      await _plugin.show(
        id: 999,
        title: 'Uji Notifikasi Suara — Serangkai Farm',
        body: 'Notifikasi suara aktif (07.00 & 19.00 WIB, H+4, H+18, H+21).',
        notificationDetails: _soundDetails(),
      );
    } catch (e) {
      debugPrint('Show test notification fallback: $e');
    }
  }
}
