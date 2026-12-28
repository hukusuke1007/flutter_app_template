import 'package:firebase_auth/firebase_auth.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/repositories/firebase_auth/auth_error_code.dart';
import '../../../core/repositories/firebase_auth/firebase_auth_repository.dart';
import '../../../core/utils/logger.dart';

final sendPasswordResetEmailProvider = Provider<SendPasswordResetEmail>(
  SendPasswordResetEmail.new,
);

class SendPasswordResetEmail {
  SendPasswordResetEmail(this._ref);

  final Ref _ref;

  Future<void> call(String email) async {
    try {
      final repository = _ref.read(firebaseAuthRepositoryProvider);
      await repository.sendPasswordResetEmail(email);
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
