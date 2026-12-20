import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Desteklenen üçüncü parti servisler.
enum ApiService { virusTotal, haveIBeenPwned }

extension ApiServiceLabel on ApiService {
  String get label => switch (this) {
        ApiService.virusTotal => 'VirusTotal',
        ApiService.haveIBeenPwned => 'HaveIBeenPwned',
      };
}

/// API anahtarlarını uygulama binary'sine gömmek yerine kullanıcıdan alır ve
/// platformun güvenli deposunda (Android Keystore / iOS Keychain) saklar.
abstract class ApiKeyStore {
  Future<String?> read(ApiService service);
  Future<void> write(ApiService service, String value);
  Future<void> delete(ApiService service);
}

class SecureApiKeyStore implements ApiKeyStore {
  final FlutterSecureStorage _storage;

  SecureApiKeyStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  String _key(ApiService s) => 'api_key_${s.name}';

  @override
  Future<String?> read(ApiService service) async {
    final value = await _storage.read(key: _key(service));
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  @override
  Future<void> write(ApiService service, String value) =>
      _storage.write(key: _key(service), value: value.trim());

  @override
  Future<void> delete(ApiService service) => _storage.delete(key: _key(service));
}

final apiKeyStoreProvider = Provider<ApiKeyStore>((ref) => SecureApiKeyStore());
