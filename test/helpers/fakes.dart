import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kashf_osint/core/security/api_key_store.dart';
import 'package:kashf_osint/features/audit_vault/domain/entities/history_entry.dart';
import 'package:kashf_osint/features/audit_vault/domain/repositories/iaudit_repository.dart';

/// Gerçek Dio'yu ağ yerine sahte yanıtlarla çalıştırır, istekleri kaydeder.
class FakeAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final (int, Object?) Function(RequestOptions options) handler;

  FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(FakeAdapter adapter) => Dio()..httpClientAdapter = adapter;

class FakeApiKeyStore implements ApiKeyStore {
  final Map<ApiService, String> keys;

  FakeApiKeyStore([Map<ApiService, String>? keys]) : keys = keys ?? {};

  @override
  Future<String?> read(ApiService service) async => keys[service];

  @override
  Future<void> write(ApiService service, String value) async =>
      keys[service] = value;

  @override
  Future<void> delete(ApiService service) async => keys.remove(service);
}

class FakeAuditRepository implements IAuditRepository {
  final List<HistoryEntry> entries = [];
  bool failOnSave = false;

  @override
  Future<void> saveSearch({
    required String target,
    required String type,
    required bool isThreatFound,
    required String resultSummary,
  }) async {
    if (failOnSave) throw Exception('disk dolu');
    entries.insert(
      0,
      HistoryEntry(
        target: target,
        type: type,
        timestamp: DateTime(2026),
        isThreatFound: isThreatFound,
        resultSummary: resultSummary,
      ),
    );
  }

  @override
  Future<List<HistoryEntry>> getHistory() async => List.of(entries);

  @override
  Future<void> clearHistory() async => entries.clear();
}
