import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:package_info_plus/package_info_plus.dart';

part 'package_info_service.g.dart';

@Deprecated('Use asyncPackageInfoService instead')
final packageInfoProvider = Provider<PackageInfo>((ref) {
  throw UnimplementedError();
});

// TODO: Remove this in the future
@Deprecated('Use asyncPackageInfoService instead')
final packageInfoServiceProvider = Provider<PackageInfoService>((ref) {
  final packageInfo = ref.watch(packageInfoProvider);

  return PackageInfoService(packageInfo);
});

// TODO: Rename this to packageInfoService and remove the old one.
@Riverpod(keepAlive: true)
Future<PackageInfoService> asyncPackageInfoService(Ref ref) async {
  return PackageInfoService(await PackageInfo.fromPlatform());
}

/// Retreive meta information about the app.
class PackageInfoService {
  PackageInfoService(this._packageInfo);

  final PackageInfo _packageInfo;

  String get version => _packageInfo.version;

  String get buildNumber => _packageInfo.buildNumber;

  String get appName => _packageInfo.appName;
}
