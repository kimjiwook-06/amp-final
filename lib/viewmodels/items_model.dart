import 'package:flutter/foundation.dart';

import '../data/item_repository.dart';
import '../models.dart';

class ItemsModel extends ChangeNotifier {
  ItemsModel(this.repository) {
    load = _read();
  }

  final ItemRepository repository;
  late Future<void> load;
  List<Item> _items = const [];
  int _readNumber = 0;
  int _writeNumber = 0;
  bool _disposed = false;

  List<Item> get items => List.unmodifiable(_items);
  Item? item(int id) => _items.where((item) => item.id == id).firstOrNull;

  Future<void> _read() async {
    final readNumber = ++_readNumber;
    final writeNumber = _writeNumber;
    final response = await repository.list();
    // 늦게 도착한 GET이 새 저장 결과를 덮지 않는다.
    if (readNumber == _readNumber && writeNumber == _writeNumber) {
      _items = response;
    }
  }

  void refresh() {
    load = _read();
    notifyListeners();
  }

  Future<Item> create(ItemDraft draft, int requestId) =>
      _store(repository.create(draft, requestId));

  Future<Item> update(Item item, ItemDraft draft) =>
      _store(repository.update(item, draft));

  Future<Item> markFound(Item item) => _store(repository.markFound(item));

  Future<Item> _store(Future<Item> request) async {
    final item = await request;
    if (!_disposed) {
      _writeNumber++;
      _items = [item, ..._items.where((old) => old.id != item.id)];
      // 쓰기 가능한 서버로 돌아왔으면 이전 오류 화면도 최신 목록을 다시 읽는다.
      refresh();
    }
    return item;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
