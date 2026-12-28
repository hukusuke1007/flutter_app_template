/// FirebaseAuthプロバイダーID
enum AuthProviderId {
  apple('apple.com'),
  google('google.com'),
  email('password');

  AuthProviderId(this.value);
  final String value;
}
