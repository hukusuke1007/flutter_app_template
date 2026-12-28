import 'package:firebase_auth/firebase_auth.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/repositories/firebase_auth/auth_error_code.dart';
import '../../../core/repositories/firebase_auth/firebase_auth_repository.dart';
import '../../../core/utils/logger.dart';

final changeEmailPasswordProvider = Provider<ChangeEmailPassword>(
  ChangeEmailPassword.new,
);

class ChangeEmailPassword {
  ChangeEmailPassword(this._ref);

  final Ref _ref;

  Future<void> call({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final repository = _ref.read(firebaseAuthRepositoryProvider);
      final email = repository.authUser?.email;
      if (email == null) {
        throw AppException(title: 'ログインしてください');
      }
      await repository.changeEmailPassword(
        email: email,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
    } on FirebaseAuthException catch (e) {
      logger.shout(e);
      if (e.code == AuthErrorCode.invalidCredential.value ||
          e.code == AuthErrorCode.wrongPassword.value) {
        throw AppException(title: '現在のパスワードが正しくありません');
      } else if (e.code == AuthErrorCode.invalidEmail.value ||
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
