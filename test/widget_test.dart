import 'package:eodi_dwotji/screens/c_result_sheet.dart';
import 'dart:async';

import 'package:eodi_dwotji/data/item_repository.dart';
import 'package:eodi_dwotji/main.dart';
import 'package:eodi_dwotji/models.dart';
import 'package:eodi_dwotji/screens/item_form.dart';
import 'package:eodi_dwotji/viewmodels/items_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const original = Item(
  id: 1,
  draft: ItemDraft(name: '무선 이어폰', location: '책상', color: '검은색', use: '음악'),
);

class FakeRepository implements ItemRepository {
  FakeRepository(this.records);
  final Map<int, Item> records;
  Completer<List<Item>>? next;
  Object? error;

  @override
  Future<List<Item>> list() async {
    if (error != null) throw error!;
    final pending = next;
    next = null;
    return pending == null ? records.values.toList() : pending.future;
  }

  @override
  Future<Item> create(ItemDraft draft, int requestId) async =>
      records[requestId] ??= Item(id: requestId, draft: draft);

  @override
  Future<Item> update(Item item, ItemDraft draft) async =>
      records[item.id] = Item(id: item.id, draft: draft);

  @override
  Future<Item> markFound(Item item) async => records[item.id] = Item(
    id: item.id,
    draft: item.draft,
    foundAt: DateTime(2026),
  );
}

void main() {
  testWidgets('GET shows loading, connection failure, retry and data', (
    tester,
  ) async {
    final pending = Completer<List<Item>>();
    final source = FakeRepository({1: original})..next = pending;
    await tester.pumpWidget(EodiApp(repository: source));
    expect(find.textContaining('불러오는 중'), findsOneWidget);
    pending.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.text('기록을 불러오지 못했어요'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('무선 이어폰'), findsOneWidget);
  });

  testWidgets('GET with no records offers capture', (tester) async {
    await tester.pumpWidget(EodiApp(repository: FakeRepository({})));
    await tester.pumpAndSettle();
    expect(find.text('첫 번째 기억을 남겨 볼까요?'), findsOneWidget);
    await tester.tap(find.text('사진으로 기록하기'));
    await tester.pumpAndSettle();
    expect(find.text('앨범에서 선택'), findsOneWidget);
  });

  testWidgets('form rejects whitespace and writes only after required values', (
    tester,
  ) async {
    final source = FakeRepository({});
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ItemsModel(source),
        child: const MaterialApp(home: ItemForm(photo: '')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '  ');
    await tester.tap(find.text('확인하고 저장'));
    await tester.pumpAndSettle();
    expect(find.text('물건 이름을 입력해 주세요.'), findsOneWidget);
    expect(find.text('위치를 입력해 주세요.'), findsOneWidget);
    expect(source.records, isEmpty);
    await tester.enterText(find.byType(TextFormField).first, '작은 노트');
    await tester.enterText(find.byType(TextFormField).at(1), '책상 서랍');
    await tester.tap(find.text('확인하고 저장'));
    await tester.pumpAndSettle();
    expect(find.text('위치를 저장했어요'), findsOneWidget);
    expect(source.records.values.single.location, '책상 서랍');
  });

  testWidgets('detail PATCH is reflected in home and feature search', (
    tester,
  ) async {
    final repository = FakeRepository({1: original});
    await tester.pumpWidget(EodiApp(repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('검은색'));
    await tester.pumpAndSettle();
    expect(find.text('검색 결과 1개'), findsOneWidget);
    await tester.tap(find.text('무선 이어폰'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('위치 수정'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), '가방 안쪽');
    await tester.tap(find.text('수정 저장'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('물건 찾기로 돌아가기'));
    await tester.pumpAndSettle();
    expect(find.text('가방 안쪽'), findsOneWidget);
    expect(repository.records[1]?.location, '가방 안쪽');
  });

  testWidgets('saved result respects reduced motion', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: ItemResult(item: original),
        ),
      ),
    );
    final animation = tester.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    );
    expect(animation.duration, Duration.zero);
  });

  test('legacy records without a timestamp still parse', () {
    final item = Item.fromJson({
      'id': 1,
      'name': '노트',
      'location': '책상',
      'x': .4,
      'y': .4,
    });
    expect(item.draft.photo, ItemDraft.samplePhoto);
    expect(item.updatedAt, isNull);
  });

  test('search matches actual field tokens, including mixed case', () {
    expect(original.matches('검은색 음악'), isTrue);
    expect(original.matches('책상 충전'), isFalse);
  });
}
