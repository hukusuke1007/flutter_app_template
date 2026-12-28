import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_app_template/core/repositories/firebase_auth/firebase_auth_repository.dart';
import 'package:flutter_app_template/core/repositories/firestore/document.dart';
import 'package:flutter_app_template/core/repositories/firestore/document_repository.dart';
import 'package:flutter_app_template/features/counter/entities/counter.dart';
import 'package:flutter_app_template/features/counter/use_cases/firestore_counter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'firestore_counter_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<FirebaseAuthRepository>(),
  MockSpec<DocumentRepository>(),
  MockSpec<DocumentReference<SnapType>>(as: #MockDocumentReference),
])
void main() {
  late MockDocumentRepository documentRepository;
  late ProviderContainer container;

  setUp(() {
    final authRepository = MockFirebaseAuthRepository();
    documentRepository = MockDocumentRepository();
    when(authRepository.loggedInUserId).thenReturn('user');
    when(
      documentRepository.fetch<Counter>(any, decode: anyNamed('decode')),
    ).thenAnswer(
      (_) async => Document(
        ref: MockDocumentReference(),
        exists: true,
        entity: const Counter(count: 5),
      ),
    );
    container = ProviderContainer.test(
      overrides: [
        firebaseAuthRepositoryProvider.overrideWithValue(authRepository),
        documentRepositoryProvider.overrideWithValue(documentRepository),
      ],
    );
  });

  test('連続で加算しても、加算分が失われないこと', () async {
    final sub = container.listen(firestoreCounterProvider, (_, _) {});
    await container.read(firestoreCounterProvider.future);
    final notifier = container.read(firestoreCounterProvider.notifier);
    await (notifier.save(1), notifier.save(1)).wait;

    expect(sub.read().value?.count, 7);

    /// 読み取った値を書き戻すのではなく、サーバー側で加算すること
    final counts = verify(
      documentRepository.save(any, data: captureAnyNamed('data')),
    ).captured.cast<Map<String, dynamic>>().map((e) => e['count']);
    expect(counts, [FieldValue.increment(1), FieldValue.increment(1)]);
  });

  test('保存に失敗しても、表示中の値を失わないこと', () async {
    final sub = container.listen(firestoreCounterProvider, (_, _) {});
    await container.read(firestoreCounterProvider.future);
    when(
      documentRepository.save(any, data: anyNamed('data')),
    ).thenThrow(Exception('offline'));
    await container.read(firestoreCounterProvider.notifier).save(1);

    expect(sub.read().hasError, isTrue);
    expect(sub.read().value?.count, 5);
  });

  test('保存中に画面を閉じても、例外にならないこと', () async {
    final completer = Completer<void>();
    when(
      documentRepository.save(any, data: anyNamed('data')),
    ).thenAnswer((_) => completer.future);
    final sub = container.listen(firestoreCounterProvider, (_, _) {});
    await container.read(firestoreCounterProvider.future);
    final future = container.read(firestoreCounterProvider.notifier).save(1);

    sub.close();
    await container.pump();
    completer.complete();

    await expectLater(future, completes);
  });
}
