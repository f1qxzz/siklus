import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siklus/core/crypto/database_key_store.dart';

class _MemorySecureStorage extends FlutterSecureStoragePlatform {
  final values = <String, String>{};
  bool dropWrites = false;

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async {
    if (!dropWrites) values[key] = value;
  }

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async => values.remove(key);

  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) async => values.containsKey(key);

  @override
  Future<Map<String, String>> readAll({
    required Map<String, String> options,
  }) async => Map.of(values);

  @override
  Future<void> deleteAll({required Map<String, String> options}) async =>
      values.clear();
}

void main() {
  late FlutterSecureStoragePlatform previousPlatform;
  late _MemorySecureStorage platform;
  late DatabaseKeyStore store;

  setUp(() {
    previousPlatform = FlutterSecureStoragePlatform.instance;
    platform = _MemorySecureStorage();
    FlutterSecureStoragePlatform.instance = platform;
    store = DatabaseKeyStore(const FlutterSecureStorage());
  });

  tearDown(() => FlutterSecureStoragePlatform.instance = previousPlatform);

  test('creates a random 256-bit key once and reuses it', () async {
    final first = await store.getOrCreate();
    final second = await store.getOrCreate();

    expect(first, matches(RegExp(r'^[a-f0-9]{64}$')));
    expect(second, first);
    expect(platform.values, hasLength(1));
  });

  test('replaces malformed stored key and rejects malformed writes', () async {
    platform.values['aipik.database-key.v1'] = 'not-a-key';

    final key = await store.getOrCreate();

    expect(key, matches(RegExp(r'^[a-f0-9]{64}$')));
    expect(platform.values['aipik.database-key.v1'], key);
    await expectLater(store.write('bad'), throwsArgumentError);
  });

  test('fails closed when the secure store does not persist the key', () async {
    platform.dropWrites = true;

    await expectLater(store.getOrCreate(), throwsStateError);
  });

  test('delete removes the stored key and random keys differ', () async {
    final key = await store.getOrCreate();
    await store.delete();

    expect(await store.readExisting(), isNull);
    expect(DatabaseKeyStore.generateKey(), isNot(key));
  });
}
