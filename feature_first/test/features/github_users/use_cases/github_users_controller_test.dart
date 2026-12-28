import 'package:flutter_app_template/core/exceptions/app_exception.dart';
import 'package:flutter_app_template/core/utils/logger.dart';
import 'package:flutter_app_template/features/github_users/entities/user.dart';
import 'package:flutter_app_template/features/github_users/repositories/github_api_repository.dart';
import 'package:flutter_app_template/features/github_users/use_cases/github_users_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart' show ProviderDisposedException;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'github_users_controller_test.mocks.dart';

/// Unit tests
/// https://docs.flutter.dev/testing#unit-tests
/// https://docs.flutter.dev/cookbook/testing/unit/mocking
@GenerateNiceMocks(
  [MockSpec<GithubApiRepository>()],
)
void main() {
  /// 前処理（テスト前に1回呼ばれる）
  setUpAll(Logger.configure);

  /// 正常系テストケース
  group('[正常系] GithubUsersController オフラインテスト', () {
    late final MockGithubApiRepository mockGithubApiRepository;

    /// 前処理（テスト前に1回呼ばれる）
    setUpAll(() {
      mockGithubApiRepository = MockGithubApiRepository();
    });

    /// 後処理（テスト後に毎回呼ばれる）
    tearDown(() {
      reset(mockGithubApiRepository); // セットされたデータを初期化するためにモックをリセットする
    });

    test(
      'ユーザーリストを取得できること',
      () async {
        /// Mockにデータをセットする
        when(
          mockGithubApiRepository.fetchUsers(since: 0, perPage: 20),
        ).thenAnswer((_) async {
          return List.generate(20, (index) {
            final id = index;
            return User(
              login: 'User $id',
              id: id,
              url: 'https://example/$id',
            );
          });
        });
        when(
          mockGithubApiRepository.fetchUsers(since: 19, perPage: 20),
        ).thenAnswer((_) async {
          return List.generate(20, (index) {
            final id = index + 20;
            return User(
              login: 'User $id',
              id: id,
              url: 'https://example/$id',
            );
          });
        }); // ページング取得用にセット

        /// ProviderにMockをセットする
        final container = ProviderContainer.test(
          overrides: [
            githubApiRepositoryProvider.overrideWithValue(
              mockGithubApiRepository,
            ),
          ],
        );

        /// テスト実施（初回取得）
        await container.read(
          githubUsersControllerProvider.future,
        ); // build内が処理されるまで待つ

        expect(
          container.read(githubUsersControllerProvider.exists),
          isTrue,
        ); // Providerのインスタンスが生成されていることを確認
        expect(
          container.read(githubUsersControllerProvider).value?.length,
          20,
        ); // リスト個数が期待値であるか確認

        /// テスト実施（ページング処理）
        await container
            .read(githubUsersControllerProvider.notifier)
            .onFetchMore();
        expect(
          container.read(githubUsersControllerProvider).value?.length,
          40,
        ); // リスト個数が期待値であるか確認

        verify(
          container
              .read(githubApiRepositoryProvider)
              .fetchUsers(since: 0, perPage: 20),
        ).called(1); // 注入したMockの関数が1回呼ばれていること（buildで1回）
        verify(
          container
              .read(githubApiRepositoryProvider)
              .fetchUsers(since: 19, perPage: 20),
        ).called(1); // 注入したMockの関数が1回呼ばれていること（onFetchMoreで1回）

        await container.pump(); // Providerが再構築されるまで待つ

        expect(
          container.read(githubUsersControllerProvider.exists),
          isFalse,
        ); // 破棄されたことを確認
      },
    );
  });

  /// 異常系テストケース
  group('[異常系] GithubUsersController オフラインテスト', () {
    late final MockGithubApiRepository mockGithubApiRepository;

    /// 前処理（テスト前に1回呼ばれる）
    setUpAll(() {
      mockGithubApiRepository = MockGithubApiRepository();
    });

    /// 後処理（テスト後に毎回呼ばれる）
    tearDown(() {
      reset(mockGithubApiRepository); // セットされたデータを初期化するためにモックをリセットする
    });

    test(
      'ユーザーリスト取得でAppExceptionが発生した場合、エラーになること',
      () async {
        /// Mockにデータをセットする
        final appException = AppException.error('error');
        when(
          mockGithubApiRepository.fetchUsers(since: 0, perPage: 20),
        ).thenThrow(
          appException,
        );

        /// ProviderにMockをセットする
        final container = ProviderContainer.test(
          overrides: [
            githubApiRepositoryProvider.overrideWithValue(
              mockGithubApiRepository,
            ),
          ],
        );

        /// テスト実施
        final controller = container.read(
          githubUsersControllerProvider.notifier,
        );
        expect(controller.future, throwsA(isA<ProviderDisposedException>()));
        expect(
          container.read(githubUsersControllerProvider.exists),
          isTrue,
        ); // Providerのインスタンスが生成されていることを確認
        expect(
          container.read(githubUsersControllerProvider).value,
          isNull,
        ); // リスト個数が期待値であるか確認

        verify(
          container
              .read(githubApiRepositoryProvider)
              .fetchUsers(since: 0, perPage: 20),
        ).called(1); // 注入したMockの関数が1回呼ばれていること（buildで1回）

        await container.pump(); // Providerが再構築されるまで待つ

        expect(
          container.read(githubUsersControllerProvider.exists),
          isFalse,
        ); // 破棄されたことを確認
      },
    );

    test('ページング取得に失敗した場合、取得済みのリストを保持したまま例外になること', () async {
      when(
        mockGithubApiRepository.fetchUsers(since: 0, perPage: 20),
      ).thenAnswer(
        (_) async => const [User(login: 'User 1', id: 1, url: 'https://a')],
      );
      when(
        mockGithubApiRepository.fetchUsers(since: 1, perPage: 20),
      ).thenThrow(AppException.error('error'));
      final container = ProviderContainer.test(
        overrides: [
          githubApiRepositoryProvider.overrideWithValue(
            mockGithubApiRepository,
          ),
        ],
      );
      final sub = container.listen(githubUsersControllerProvider, (_, _) {});
      await container.read(githubUsersControllerProvider.future);

      await expectLater(
        container.read(githubUsersControllerProvider.notifier).onFetchMore(),
        throwsA(isA<AppException>()),
      );
      expect(sub.read().hasError, isFalse);
      expect(sub.read().value?.length, 1);
    });
  });
}
