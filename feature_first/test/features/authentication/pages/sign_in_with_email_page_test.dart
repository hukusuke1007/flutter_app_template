// ignore_for_file: scoped_providers_should_specify_dependencies
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_app_template/core/repositories/firebase_auth/auth_error_code.dart';
import 'package:flutter_app_template/core/repositories/firebase_auth/firebase_auth_repository.dart';
import 'package:flutter_app_template/core/utils/logger.dart';
import 'package:flutter_app_template/features/authentication/pages/sign_in_with_email_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'sign_in_with_email_page_test.mocks.dart';

/// Widget tests
/// https://docs.flutter.dev/testing#widget-tests
/// https://docs.flutter.dev/cookbook/testing/unit/mocking
@GenerateNiceMocks(
  [MockSpec<FirebaseAuthRepository>(), MockSpec<UserCredential>()],
)
void main() {
  /// テストで利用する定数を定義
  const email = 'sample@sample.com';
  const password = 'Password1234';

  /// 前処理（テスト前に1回呼ばれる）
  setUpAll(Logger.configure);

  /// 正常系テストケース
  group('[正常系] SignInWithEmailPage オフラインテスト', () {
    late final MockFirebaseAuthRepository mockFirebaseAuthRepository;

    /// 前処理（テスト前に1回呼ばれる）
    setUpAll(() {
      mockFirebaseAuthRepository = MockFirebaseAuthRepository();
    });

    /// 後処理（テスト後に毎回呼ばれる）
    tearDown(() {
      reset(mockFirebaseAuthRepository); // セットされたデータを初期化するためにモックをリセットする
    });

    testWidgets('メールアドレスとパスワードを入力して、ログインできること', (tester) async {
      /// Mockにデータをセットする
      when(
        mockFirebaseAuthRepository.signInWithEmailAndPassword(email, password),
      ).thenAnswer((_) async {
        return MockUserCredential();
      });

      /// Widgetを構築
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            // ProviderにMockをセットする
            firebaseAuthRepositoryProvider.overrideWithValue(
              mockFirebaseAuthRepository,
            ),
          ],
          child: const MaterialApp(
            home: SignInWithEmailPage(),
          ),
        ),
      );

      /// テスト実施
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('emailTextField')),
          matching: find.byType(TextFormField),
        ),
        email,
      ); // メールアドレスを入力
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('passwordTextField')),
          matching: find.byType(TextFormField),
        ),
        password,
      ); // パスワードを入力
      await tester.tap(find.byType(FilledButton)); // ボタンをタップ
      await tester.pumpAndSettle(); // アニメーションが発生するので終わるまで待ち、処理後の状態を反映する
      expect(find.text('ログインしました'), findsOneWidget); // 期待する文言が表示されていること
    });

    testWidgets('メールアドレスの前後に空白があっても、取り除いてログインすること', (tester) async {
      /// Mockにデータをセットする
      when(
        mockFirebaseAuthRepository.signInWithEmailAndPassword(email, password),
      ).thenAnswer((_) async {
        return MockUserCredential();
      });

      /// Widgetを構築
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            // ProviderにMockをセットする
            firebaseAuthRepositoryProvider.overrideWithValue(
              mockFirebaseAuthRepository,
            ),
          ],
          child: const MaterialApp(
            home: SignInWithEmailPage(),
          ),
        ),
      );

      /// テスト実施
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('emailTextField')),
          matching: find.byType(TextFormField),
        ),
        ' $email ',
      ); // メールアドレスを入力
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('passwordTextField')),
          matching: find.byType(TextFormField),
        ),
        password,
      ); // パスワードを入力
      await tester.tap(find.byType(FilledButton)); // ボタンをタップ
      await tester.pumpAndSettle(); // アニメーションが発生するので終わるまで待ち、処理後の状態を反映する
      verify(
        mockFirebaseAuthRepository.signInWithEmailAndPassword(email, password),
      ).called(1); // 空白を取り除いた値が渡されていること
    });
  });

  /// 異常系テストケース
  group('[異常系] SignInWithEmailPage オフラインテスト', () {
    late final MockFirebaseAuthRepository mockFirebaseAuthRepository;

    /// 前処理（テスト前に1回呼ばれる）
    setUpAll(() {
      mockFirebaseAuthRepository = MockFirebaseAuthRepository();
    });

    /// 後処理（テスト後に毎回呼ばれる）
    tearDown(() {
      reset(mockFirebaseAuthRepository); // セットされたデータを初期化するためにモックをリセットする
    });

    testWidgets('メールアドレスとパスワードを入力して、「メールアドレスが正しくない」エラーが発生すること', (tester) async {
      /// Mockにデータをセットする
      when(
        mockFirebaseAuthRepository.signInWithEmailAndPassword(email, password),
      ).thenThrow(
        FirebaseAuthException(code: AuthErrorCode.invalidEmail.value),
      );

      /// Widgetを構築
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            // ProviderにMockをセットする
            firebaseAuthRepositoryProvider.overrideWithValue(
              mockFirebaseAuthRepository,
            ),
          ],
          child: const MaterialApp(
            home: SignInWithEmailPage(),
          ),
        ),
      );

      /// テスト実施
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('emailTextField')),
          matching: find.byType(TextFormField),
        ),
        email,
      ); // メールアドレスを入力
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('passwordTextField')),
          matching: find.byType(TextFormField),
        ),
        password,
      ); // パスワードを入力
      await tester.tap(find.byType(FilledButton)); // ボタンをタップ
      await tester.pumpAndSettle(); // アニメーションが発生するので終わるまで待ち、処理後の状態を反映する
      expect(
        find.text('メールアドレスもしくはパスワードが正しくありません'),
        findsOneWidget,
      ); // 期待する文言が表示されていること
    });
  });
}
