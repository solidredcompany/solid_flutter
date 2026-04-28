// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uuid.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(uuidRepository)
const uuidRepositoryProvider = UuidRepositoryProvider._();

final class UuidRepositoryProvider
    extends $FunctionalProvider<UuidRepository, UuidRepository, UuidRepository>
    with $Provider<UuidRepository> {
  const UuidRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'uuidRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$uuidRepositoryHash();

  @$internal
  @override
  $ProviderElement<UuidRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UuidRepository create(Ref ref) {
    return uuidRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UuidRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UuidRepository>(value),
    );
  }
}

String _$uuidRepositoryHash() => r'16d106e73f917d4f26e94e53661ad9baa27d779d';
