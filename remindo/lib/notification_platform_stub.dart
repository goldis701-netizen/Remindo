Future<bool> get notificationPermissionGranted async => false;

Future<bool> requestNotificationPermission() async => false;

Future<void> scheduleBrowserNotification({
  required int id,
  required String title,
  required String body,
  required DateTime scheduledAt,
}) async {}

Future<void> cancelBrowserNotification(int id) async {}
