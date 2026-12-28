import 'package:firebase_auth/firebase_auth.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/repositories/firebase_auth/auth_error_code.dart';
import '../../../core/repositories/firebase_auth/firebase_auth_repository.dart';
import '../../../core/utils/logger.dart';

final changeEmailAddressProvider = Provider<ChangeEmailAddress>(
  ChangeEmailAddress.new,
);

class ChangeEmailAddress {
  ChangeEmailAddress(this._ref);

  final Ref _ref;

  Future<void> call({required String newEmail, required String password})
  // ignore: unnecessary_async
  async {
    try {
      final repository = _ref.read(firebaseAuthRepositoryProvider);
      final oldEmail = repository.authUser?.email;
      if (oldEmail == null) {
        throw AppException(title: 'ログインしてください');
      }
      // TODO(shohei): 未実装
      throw AppException(
        title: 'メールアドレスの変更はFirebaseFunctionでしかできませんので実装してください',
      );
    } on FirebaseAuthException catch (e) {
      logger.shout(e);

      if (e.code == AuthErrorCode.invalidEmail.value ||
          e.code == AuthErrorCode.missingAndroidPkgName.value ||
          e.code == AuthErrorCode.missingContinueUri.value ||
          e.code == AuthErrorCode.missingIosBundleId.value ||
          e.code == AuthErrorCode.invalidContinueUri.value ||
          e.code == AuthErrorCode.unauthorizedContinueUri.value ||
          e.code == AuthErrorCode.userNotFound.value) {
        throw AppException(title: 'エラーが発生しました');
      } else {
        throw AppException(title: '不明なエラーです ${e.message}');
      }
    }
  }
}
