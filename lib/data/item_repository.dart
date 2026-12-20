import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models.dart';

abstract interface class ItemRepository {
  Future<List<Item>> list();
  Future<Item> create(ItemDraft draft, int requestId);
  Future<Item> update(Item item, ItemDraft draft);
  Future<Item> markFound(Item item);
}

class JsonItemRepository implements ItemRepository {
  JsonItemRepository({http.Client? client, String? base})
    : _client = client ?? http.Client(),
      _base = base ?? apiBase;

  final http.Client _client;
  final String _base;
  static const _headers = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _uri([int? id]) =>
      Uri.parse(id == null ? '$_base/items' : '$_base/items/$id');

  Future<Object?> _decode(Future<http.Response> request) async {
    final response = await request.timeout(const Duration(seconds: 6));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('HTTP ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<Item> _item(Future<http.Response> request) async =>
      Item.fromJson(await _decode(request) as Map<String, dynamic>);

  @override
  Future<List<Item>> list() async =>
      (await _decode(_client.get(_uri())) as List)
          .map((value) => Item.fromJson(value as Map<String, dynamic>))
          .toList();

  @override
  Future<Item> create(ItemDraft draft, int requestId) => _item(
    _client.post(
      _uri(),
      headers: _headers,
      body: jsonEncode({
        ...draft.toJson(),
        'id': requestId,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      }),
    ),
  );

  @override
  Future<Item> update(Item item, ItemDraft draft) {
    final fields = draft.toJson()
      ..['updatedAt'] = DateTime.now().toUtc().toIso8601String();
    if (draft.photo != item.draft.photo) {
      fields
        ..['x'] = null
        ..['y'] = null;
    }
    return _patch(item, fields);
  }

  @override
  Future<Item> markFound(Item item) =>
      _patch(item, {'foundAt': DateTime.now().toUtc().toIso8601String()});

  Future<Item> _patch(Item item, Map<String, Object?> fields) => _item(
    _client.patch(_uri(item.id), headers: _headers, body: jsonEncode(fields)),
  );

  void close() => _client.close();
}
