import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'uuid.g.dart';

@Riverpod(keepAlive: true)
UuidRepository uuidRepository(Ref ref) {
  return UuidRepository(const Uuid());
}

class UuidRepository {
  UuidRepository(this._uuid);

  final Uuid _uuid;

  String v4() => _uuid.v4();
}
