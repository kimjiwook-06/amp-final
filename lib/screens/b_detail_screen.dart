import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/items_model.dart';
import '../widgets.dart';
import 'c_result_sheet.dart';
import 'item_form.dart';

class ItemDetail extends StatefulWidget {
  const ItemDetail({super.key, required this.itemId});
  final int itemId;

  @override
  State<ItemDetail> createState() => _ItemDetailState();
}

class _ItemDetailState extends State<ItemDetail> {
  bool busy = false;
  String? error;

  Future<void> markFound() async {
    final model = context.read<ItemsModel>();
    final item = model.item(widget.itemId);
    if (item == null || busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final saved = await model.markFound(item);
      if (mounted) {
        await Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => ItemResult(item: saved, found: true),
          ),
        );
      }
    } catch (_) {
      if (mounted) setState(() => error = '연결을 확인하고 다시 눌러 주세요.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = context.watch<ItemsModel>().item(widget.itemId);
    return Scaffold(
      appBar: AppBar(title: const Text('물건 상세')),
      body: item == null
          ? const Center(child: Text('이 기록을 찾을 수 없어요.'))
          : ContentPage(
              children: [
                heading(item.name, size: 30),
                const SizedBox(height: 14),
                if (item.draft.photo.isNotEmpty) ...[
                  ScenePhoto(item: item),
                  const SizedBox(height: 14),
                ],
                Surface(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '마지막으로 기록한 위치',
                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      heading(item.location, size: 20),
                      const SizedBox(height: 6),
                      Text(
                        formatDate(item.updatedAt),
                        style: const TextStyle(color: muted),
                      ),
                      if (item.foundAt != null)
                        Text('찾음  ${formatDate(item.foundAt)}'),
                      if (item.draft.color.isNotEmpty ||
                          item.draft.use.isNotEmpty) ...[
                        const Divider(height: 24),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (item.draft.color.isNotEmpty)
                              pill(item.draft.color),
                            if (item.draft.use.isNotEmpty) pill(item.draft.use),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                FilledButton.icon(
                  onPressed: busy ? null : markFound,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(busy ? '기록 중…' : '찾았어요'),
                ),
                OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ItemForm(
                              existing: item,
                              photo: item.draft.photo,
                            ),
                          ),
                        ),
                  icon: const Icon(Icons.edit_location_alt_outlined),
                  label: const Text('위치 수정'),
                ),
              ],
            ),
    );
  }
}
