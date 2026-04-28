// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cacheRepository)
const cacheRepositoryProvider = CacheRepositoryProvider._();

final class CacheRepositoryProvider extends $FunctionalProvider<CacheRepository,
    CacheRepository, CacheRepository> with $Provider<CacheRepository> {
  const CacheRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'cacheRepositoryProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$cacheRepositoryHash();

  @$internal
  @override
  $ProviderElement<CacheRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CacheRepository create(Ref ref) {
    return cacheRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CacheRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CacheRepository>(value),
    );
  }
}

String _$cacheRepositoryHash() => r'bff5aedc207e3db1b6d84e778593529fe38bb7d9';

@ProviderFor(imagePicker)
const imagePickerProvider = ImagePickerProvider._();

final class ImagePickerProvider
    extends $FunctionalProvider<ImagePicker, ImagePicker, ImagePicker>
    with $Provider<ImagePicker> {
  const ImagePickerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'imagePickerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$imagePickerHash();

  @$internal
  @override
  $ProviderElement<ImagePicker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImagePicker create(Ref ref) {
    return imagePicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImagePicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImagePicker>(value),
    );
  }
}

String _$imagePickerHash() => r'2ae0b88e80e37157b78cdb7dac4c1625b2e86efd';
