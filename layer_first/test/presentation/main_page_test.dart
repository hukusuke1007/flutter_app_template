import 'package:flutter/services.dart';
import 'package:flutter_app_template/model/repositories/github_api/github_api_repository.dart';
import 'package:flutter_app_template/model/repositories/shared_preferences/shared_preference_repository.dart';
import 'package:flutter_app_template/presentation/pages/local_counter/local_counter_page.dart';
import 'package:flutter_app_template/presentation/pages/main/main_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';

import 'main_page_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<GithubApiRepository>(),
  MockSpec<SharedPreferencesRepository>(),
])
void main() {
  testWidgets('戻る操作で、タブ内の画面を閉じてからアプリを終了すること', (tester) async {
    final methods = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        methods.add(call.method);
        return null;
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          githubApiRepositoryProvider.overrideWithValue(
            MockGithubApiRepository(),
          ),
          sharedPreferencesRepositoryProvider.overrideWithValue(
            MockSharedPreferencesRepository(),
          ),
        ],
        child: const MaterialApp(home: MainPage()),
      ),
    );
    await tester.pumpAndSettle();

    /// タブ内で画面を開く
    Navigator.of(tester.element(find.byType(LocalCounterPage))).push<void>(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('detail'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsOne);

    /// 1回目はタブ内の画面を閉じる
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsNothing);
    expect(methods, isNot(contains('SystemNavigator.pop')));

    /// 2回目はアプリを終了する
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(methods, contains('SystemNavigator.pop'));
  });
}
