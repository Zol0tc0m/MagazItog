import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: androidSettings);

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'order_channel',
      'Заказы',
      description: 'Уведомления об оформлении заказов',
      importance: Importance.max,
      playSound: true,
    );

    await _notifications.initialize(settings);

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> showOrderNotification(String customerName) async {
    const androidDetails = AndroidNotificationDetails(
      'order_channel', 
      'Заказы',
      channelDescription: 'Уведомления об оформлении заказов',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      fullScreenIntent: false, 
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecond,
      'Заказ оформлен!',
      '$customerName, ваш заказ принят. Ждите доставку!',
      details,
    );
  }
}