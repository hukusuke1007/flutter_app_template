import 'package:flutter_app_template/core/repositories/local_notification/local_notification_repository.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'local_notification_repository_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<FlutterLocalNotificationsPlugin>(),
  MockSpec<AndroidFlutterLocalNotificationsPlugin>(),
])
void main() {
  test('バッジとサウンドの権限指定が、それぞれ対応する設定に渡ること', () async {
    final plugin = MockFlutterLocalNotificationsPlugin();
    await LocalNotificationRepository(plugin).configure(
      requestBadgePermission: false,
    );

    final settings =
        verify(
              plugin.initialize(settings: captureAnyNamed('settings')),
            ).captured.single
            as InitializationSettings;
    expect(settings.iOS?.requestBadgePermission, isFalse);
    expect(settings.iOS?.requestSoundPermission, isTrue);
  });

  test('Androidでも通知の権限を要求できること', () async {
    final plugin = MockFlutterLocalNotificationsPlugin();
    final android = MockAndroidFlutterLocalNotificationsPlugin();
    when(
      plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >(),
    ).thenReturn(android);
    when(
      android.requestNotificationsPermission(),
    ).thenAnswer((_) async => true);

    expect(await LocalNotificationRepository(plugin).requestPermission(), true);
  });
}
