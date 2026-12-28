import 'package:flutter_app_template/core/utils/logger.dart';
import 'package:flutter_app_template/features/app_wrapper/pages/main_page.dart';
import 'package:flutter_app_template/features/start_up/pages/start_up_page.dart';
import 'package:flutter_app_template/features/start_up/use_cases/start_up.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(Logger.configure);

  Future<void> pumpApp(
    WidgetTester tester,
    Future<StartUpResultType> Function() startUp,
  ) => tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [startUpProvider.overrideWith((_) => startUp())],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: StartUpPage.pagePath,
          routes: [
            GoRoute(
              path: StartUpPage.pagePath,
              builder: (_, _) => const StartUpPage(),
            ),
            GoRoute(
              path: MainPage.pagePath,
              builder: (_, _) => const Text('main'),
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('起動処理に成功した場合、メイン画面へ遷移すること', (tester) async {
    await pumpApp(tester, () async => StartUpResultType.success);
    await tester.pumpAndSettle();
    expect(find.text('main'), findsOne);
  });

  testWidgets('起動処理に失敗した後、リトライで成功した場合もメイン画面へ遷移すること', (tester) async {
    var count = 0;
    await pumpApp(tester, () async {
      count++;
      if (count == 1) {
        throw Exception('offline');
      }
      return StartUpResultType.success;
    });
    await tester.pumpAndSettle();
    expect(find.text('main'), findsNothing);

    await tester.tap(find.text('リトライ'));
    await tester.pumpAndSettle();
    expect(find.text('main'), findsOne);
  });
}
