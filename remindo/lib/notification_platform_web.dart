import 'dart:async';
// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

final Map<int, Timer> _scheduledNotifications = {};
final Map<int, html.Notification> _activeNotifications = {};

Future<bool> get notificationPermissionGranted async =>
    html.Notification.supported && html.Notification.permission == 'granted';

Future<bool> requestNotificationPermission() async {
  if (!html.Notification.supported) {
    return false;
  }
  return await html.Notification.requestPermission() == 'granted';
}

Future<void> scheduleBrowserNotification({
  required int id,
  required String title,
  required String body,
  required DateTime scheduledAt,
}) async {
  await cancelBrowserNotification(id);
  if (!await notificationPermissionGranted) {
    return;
  }

  final delay = scheduledAt.difference(DateTime.now());
  if (delay.isNegative) {
    return;
  }

  _scheduledNotifications[id] = Timer(delay, () {
    _scheduledNotifications.remove(id);
    if (html.Notification.permission == 'granted') {
      _activeNotifications[id] = html.Notification(title, body: body);
    }
  });
}

Future<void> cancelBrowserNotification(int id) async {
  _scheduledNotifications.remove(id)?.cancel();
  _activeNotifications.remove(id)?.close();
}
