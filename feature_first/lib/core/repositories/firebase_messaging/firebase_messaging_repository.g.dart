// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firebase_messaging_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(firebaseMessagingRepository)
final firebaseMessagingRepositoryProvider =
    FirebaseMessagingRepositoryProvider._();

final class FirebaseMessagingRepositoryProvider
    extends
        $FunctionalProvider<
          FirebaseMessagingRepository,
          FirebaseMessagingRepository,
          FirebaseMessagingRepository
        >
    with $Provider<FirebaseMessagingRepository> {
  FirebaseMessagingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firebaseMessagingRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firebaseMessagingRepositoryHash();

  @$internal
  @override
  $ProviderElement<FirebaseMessagingRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FirebaseMessagingRepository create(Ref ref) {
    return firebaseMessagingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirebaseMessagingRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirebaseMessagingRepository>(value),
    );
  }
}

String _$firebaseMessagingRepositoryHash() =>
    r'03a806df869ddb4ea4066cae066c811ab9712d8f';
