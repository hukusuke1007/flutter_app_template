// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_api_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(githubApiRepository)
final githubApiRepositoryProvider = GithubApiRepositoryProvider._();

final class GithubApiRepositoryProvider
    extends
        $FunctionalProvider<
          GithubApiRepository,
          GithubApiRepository,
          GithubApiRepository
        >
    with $Provider<GithubApiRepository> {
  GithubApiRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'githubApiRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$githubApiRepositoryHash();

  @$internal
  @override
  $ProviderElement<GithubApiRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GithubApiRepository create(Ref ref) {
    return githubApiRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GithubApiRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GithubApiRepository>(value),
    );
  }
}

String _$githubApiRepositoryHash() =>
    r'caa6e03b453cf9112d2aa0113bbc99c0abe56305';
