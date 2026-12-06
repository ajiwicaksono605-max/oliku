import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/service_record.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings: settings);

    await requestPermission();
  }

  Future<void> requestPermission() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await android?.requestNotificationsPermission();
  }

  Future<void> checkOilReminder({
    required ServiceRecord latestOilChange,
    required int currentKm,
  }) async {
    const kmInterval = 2000;
    const monthInterval = 3;

    final targetKm = latestOilChange.kilometer + kmInterval;
    final targetDate = DateTime(
      latestOilChange.date.year,
      latestOilChange.date.month + monthInterval,
      latestOilChange.date.day,
    );
    final isKmDue = currentKm >= targetKm;
    final isDateDue = !DateTime.now().isBefore(targetDate);

    if (!isKmDue && !isDateDue) return;

    const androidDetails = AndroidNotificationDetails(
      'oliku_oil_reminder',
      'Pengingat Ganti Oli',
      channelDescription: 'Notifikasi pengingat perawatan oli kendaraan',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);
    final reasons = [
      if (isKmDue) 'KM kendaraan $currentKm (target $targetKm KM)',
      if (isDateDue)
        'interval waktu sejak ${_formatDate(latestOilChange.date)}',
    ].join(' dan ');

    await _notifications.show(
      id: 1001,
      title: 'Waktunya Ganti Oli!',
      body: 'Segera ganti oli: $reasons.',
      notificationDetails: details,
    );
  }

  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'oliku_oil_reminder',
      'Pengingat Ganti Oli',
      channelDescription: 'Notifikasi pengingat perawatan oli kendaraan',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: 1002,
      title: 'Tes Notifikasi',
      body: 'Notifikasi Oliku berhasil ditampilkan.',
      notificationDetails: details,
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
