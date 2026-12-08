import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';

/// Posts a system notification when a job ends while the app isn't on screen
/// (every platform). Nothing leaves the device: these are local notifications.
@lazySingleton
final class JobNotificationService {
  static const _channelId = 'results';

  // Windows toast activation id; any fixed GUID works, it only has to stay the same.
  static const _windowsGuid = '5f0a7c3e-9b4d-4e7a-8f61-2c8d3b9e1a47';

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool?>? _ready;

  /// Whether the app is on screen; its own toasts tell the user then.
  bool get appVisible => WidgetsBinding.instance.lifecycleState == .resumed;

  /// Asks for permission where the system has one (Android 13+, iOS, macOS).
  Future<void> requestPermission() async {
    await _init();
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
    await _plugin
        .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  }

  /// Shows one job's result; a later result for the same [jobId] replaces it.
  Future<void> show({required String jobId, required String title, required String body}) async {
    await _init();
    await _plugin.show(
      id: jobId.hashCode & 0x7fffffff,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          NotificationMessages.resultsChannel,
          channelDescription: NotificationMessages.resultsChannelBody,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
        linux: LinuxNotificationDetails(),
        windows: WindowsNotificationDetails(),
      ),
    );
  }

  Future<bool?> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      // Permission is asked when the first job starts, not at launch.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
      linux: LinuxInitializationSettings(defaultActionName: NotificationMessages.open),
      windows: WindowsInitializationSettings(
        appName: AboutMessages.appName,
        appUserModelId: 'com.gss.MediaTool',
        guid: _windowsGuid,
      ),
    ),
  );
}
