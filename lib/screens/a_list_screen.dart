import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/items_model.dart';
import '../widgets.dart';
import 'b_detail_screen.dart';
import 'capture_screen.dart';
import 'dark_pattern.dart';

class FindHome extends StatefulWidget {
  const FindHome({super.key});

  @override
  State<FindHome> createState() => _FindHomeState();
}

class _FindHomeState extends State<FindHome> {
  final query = TextEditingController();
  int tab = 0;

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  void add() => Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => const CaptureScreen()),
  );

  void changeQuery(String value) {
    query.text = value;
    setState(() => tab = 0);
  }

  void selectTab(int index) {
    if (index == 2) {
      add();
    } else {
      setState(() => tab = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ItemsModel>();
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final searching = tab == 0 && query.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_searching_rounded, color: green),
            const SizedBox(width: 10),
            heading('어디 뒀지?', size: 21),
          ],
        ),
        actions: [
          IconButton(
            onPressed: model.refresh,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: '기록 새로고침',
          ),
          PopupMenuButton(
            tooltip: '학습용 설계 예시',
            itemBuilder: (_) => const [
              PopupMenuItem(value: true, child: Text('다크패턴 예시')),
            ],
            onSelected: (_) => showDarkPattern(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: selectTab,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.search), label: '물건 찾기'),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  label: '내 기록',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_a_photo_outlined),
                  label: '사진 기록',
                ),
              ],
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1060),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                wide ? 36 : 20,
                16,
                wide ? 36 : 20,
                32,
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                if (wide)
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('물건 찾기'),
                        selected: tab == 0,
                        onSelected: (_) => selectTab(0),
                      ),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text('내 기록'),
                        selected: tab == 1,
                        onSelected: (_) => selectTab(1),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: add,
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: const Text('사진 기록'),
                      ),
                    ],
                  ),
                if (wide) const SizedBox(height: 22),
                Surface(
                  color: const Color(0xFFE8F0E3),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading(tab == 0 ? '무엇을 찾고 있나요?' : '내 물건 기록', size: 27),
                      const SizedBox(height: 6),
                      Text(
                        tab == 0
                            ? '이름이 기억 안 나면 색이나 용도를 입력해 보세요.'
                            : '사진과 마지막으로 기록한 위치를 확인해 보세요.',
                        style: const TextStyle(color: muted),
                      ),
                      if (tab == 0) ...[
                        const SizedBox(height: 18),
                        TextField(
                          controller: query,
                          textInputAction: TextInputAction.search,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => FocusScope.of(context).unfocus(),
                          decoration: InputDecoration(
                            labelText: '이름, 색, 용도로 검색',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: searching
                                ? IconButton(
                                    onPressed: () => changeQuery(''),
                                    icon: const Icon(Icons.close),
                                    tooltip: '검색 지우기',
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: ['검은색', '음악', '충전']
                              .map(
                                (value) => ActionChip(
                                  label: Text(value),
                                  onPressed: () => changeQuery(value),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FutureBuilder<void>(
                  future: model.load,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done &&
                        model.items.isEmpty) {
                      return const LoadingView();
                    }
                    if (snapshot.hasError && model.items.isEmpty) {
                      return ErrorView(onRetry: model.refresh);
                    }
                    final shown = model.items
                        .where((item) => !searching || item.matches(query.text))
                        .toList();
                    if (shown.isEmpty) {
                      return EmptyView(
                        search: searching,
                        onAdd: searching ? () => changeQuery('') : add,
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (snapshot.hasError)
                          TextButton.icon(
                            onPressed: model.refresh,
                            icon: const Icon(Icons.cloud_off),
                            label: const Text('최신 기록 불러오기 실패 · 다시 시도'),
                          ),
                        heading(
                          searching
                              ? '검색 결과 ${shown.length}개'
                              : '기록 ${shown.length}개',
                          size: 18,
                        ),
                        const SizedBox(height: 10),
                        for (final item in shown)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _ItemCard(item: item),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item});
  final Item item;

  @override
  Widget build(BuildContext context) => Surface(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFE8F0E3),
        foregroundColor: green,
        child: Icon(itemIcon(item.icon)),
      ),
      title: Text(
        item.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        item.location,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Icon(
        item.foundAt == null ? Icons.chevron_right : Icons.check_circle_outline,
        color: green,
      ),
      onTap: () => Navigator.push<void>(
        context,
        MaterialPageRoute(builder: (_) => ItemDetail(itemId: item.id)),
      ),
    ),
  );
}
