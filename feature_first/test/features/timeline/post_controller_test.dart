import 'package:flutter_app_template/core/exceptions/app_exception.dart';
import 'package:flutter_app_template/core/repositories/firebase_auth/firebase_auth_repository.dart';
import 'package:flutter_app_template/core/repositories/firestore/document_repository.dart';
import 'package:flutter_app_template/features/timeline/use_cases/post_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'post_controller_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<FirebaseAuthRepository>(),
  MockSpec<DocumentRepository>(),
])
void main() {
  test('ログインしていない場合、投稿できたように見せず例外になること', () async {
    final authRepository = MockFirebaseAuthRepository();
    when(authRepository.loggedInUserId).thenReturn(null);
    final container = ProviderContainer.test(
      overrides: [
        firebaseAuthRepositoryProvider.overrideWithValue(authRepository),
        documentRepositoryProvider.overrideWithValue(MockDocumentRepository()),
      ],
    );
    final notifier = container.read(
      postControllerProvider(posterId: null, postId: null).notifier,
    );

    await expectLater(
      notifier.onCreate(text: 'text'),
      throwsA(isA<AppException>()),
    );
  });
}
