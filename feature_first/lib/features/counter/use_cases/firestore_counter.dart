import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/repositories/firebase_auth/firebase_auth_repository.dart';
import '../../../core/repositories/firestore/document_repository.dart';
import '../../../core/use_cases/authentication/auth_state_controller.dart';
import '../entities/counter.dart';

part 'firestore_counter.g.dart';

@riverpod
class FirestoreCounter extends _$FirestoreCounter {
  @override
  Future<Counter?> build() async {
    ref.watch(authStateControllerProvider);

    final userId = ref.watch(firebaseAuthRepositoryProvider).loggedInUserId;
    if (userId == null) {
      throw AppException(title: 'ログインしてください');
    }
    final doc = await ref
        .watch(documentRepositoryProvider)
        .fetch<Counter>(
          Counter.docPath(userId),
          decode: Counter.fromJson,
        );
    return doc.entity;
  }

  Future<void> save(int incrementCount) async {
    if (state.isLoading) {
      return;
    }
    final result = await AsyncValue.guard(() async {
      final userId = ref.read(firebaseAuthRepositoryProvider).loggedInUserId;
      if (userId == null) {
        throw AppException(title: 'ログインしてください');
      }
      final counter = state.value ?? const Counter();

      /// 取得済みの値に加算して保存すると、連打や複数端末で同時に更新した場合に加算分が失われる。
      /// そのためサーバー側で加算する
      await ref
          .read(documentRepositoryProvider)
          .save(
            Counter.docPath(userId),
            data: {
              ...counter.toDoc,
              'count': FieldValue.increment(incrementCount),
            },
          );
      final latest = state.value ?? counter;
      return latest.copyWith(count: (latest.count ?? 0) + incrementCount);
    });

    /// 保存中に画面が閉じられた場合は反映しない
    if (ref.mounted) {
      state = result;
    }
  }
}
