// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_info_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(asyncPackageInfoService)
const asyncPackageInfoServiceProvider = AsyncPackageInfoServiceProvider._();

final class AsyncPackageInfoServiceProvider extends $FunctionalProvider<
        AsyncValue<PackageInfoService>,
        PackageInfoService,
        FutureOr<PackageInfoService>>
    with
        $FutureModifier<PackageInfoService>,
        $FutureProvider<PackageInfoService> {
  const AsyncPackageInfoServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'asyncPackageInfoServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$asyncPackageInfoServiceHash();

  @$internal
  @override
  $FutureProviderElement<PackageInfoService> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PackageInfoService> create(Ref ref) {
    return asyncPackageInfoService(ref);
  }
}

String _$asyncPackageInfoServiceHash() =>
    r'a7e6d87dd9a410f5df852ffe46ebc22dba4ac97a';
