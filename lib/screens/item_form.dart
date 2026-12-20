import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/items_model.dart';
import '../widgets.dart';
import 'c_result_sheet.dart';

class ItemForm extends StatefulWidget {
  const ItemForm({
    super.key,
    required this.photo,
    this.existing,
    this.suggestion = false,
  });
  final String photo;
  final Item? existing;
  final bool suggestion;

  @override
  State<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<ItemForm> {
  final form = GlobalKey<FormState>();
  final requestId = DateTime.now().microsecondsSinceEpoch;
  late final TextEditingController name, location, color, use;
  bool busy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    final draft = widget.existing?.draft;
    name = TextEditingController(
      text: draft?.name ?? (widget.suggestion ? '다이어리' : ''),
    );
    location = TextEditingController(text: draft?.location ?? '');
    color = TextEditingController(
      text: draft?.color ?? (widget.suggestion ? '남색' : ''),
    );
    use = TextEditingController(
      text: draft?.use ?? (widget.suggestion ? '메모' : ''),
    );
  }

  @override
  void dispose() {
    for (final controller in [name, location, color, use]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    final draft = ItemDraft(
      name: name.text.trim(),
      location: location.text.trim(),
      color: color.text.trim(),
      use: use.text.trim(),
      photo: widget.photo,
      icon: widget.existing?.icon ?? (widget.suggestion ? 'notebook' : 'box'),
    );
    try {
      final model = context.read<ItemsModel>();
      final existing = widget.existing;
      final saved = existing == null
          ? await model.create(draft, requestId)
          : await model.update(existing, draft);
      if (mounted) {
        await Navigator.pushReplacement<void, void>(
          context,
          MaterialPageRoute(builder: (_) => ItemResult(item: saved)),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = '저장 응답을 받지 못했어요. 연결을 확인하고 다시 시도해 주세요.';
        });
      }
    }
  }

  Widget field(
    TextEditingController controller,
    String label,
    int max, {
    String? requiredMessage,
  }) => TextFormField(
    controller: controller,
    enabled: !busy,
    maxLength: max,
    textInputAction: TextInputAction.next,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    decoration: InputDecoration(labelText: label, counterText: ''),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return requiredMessage;
      if (text.length > max) return '$max 자 이내로 입력해 주세요.';
      return null;
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.existing == null ? '기록 확인' : '위치 수정')),
    body: PopScope(
      canPop: !busy,
      child: ContentPage(
        children: [
          heading(
            widget.existing == null ? '사진 속 물건을 확인해요' : '마지막 위치를 바꿔요',
            size: 25,
          ),
          const SizedBox(height: 10),
          if (widget.suggestion)
            const Text(
              'AI 생성 후보 · 미리 준비한 이름입니다. 사진을 보고 고쳐 주세요.',
              style: TextStyle(color: green),
            ),
          const SizedBox(height: 12),
          Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field(name, '물건 이름', 40, requiredMessage: '물건 이름을 입력해 주세요.'),
                const SizedBox(height: 12),
                field(location, '놓아 둔 위치', 80, requiredMessage: '위치를 입력해 주세요.'),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, box) {
                    final colorField = field(color, '색 (선택)', 30);
                    final useField = field(use, '용도 (선택)', 40);
                    return box.maxWidth >= 260
                        ? Row(
                            children: [
                              Expanded(child: colorField),
                              const SizedBox(width: 12),
                              Expanded(child: useField),
                            ],
                          )
                        : Column(
                            children: [
                              colorField,
                              const SizedBox(height: 12),
                              useField,
                            ],
                          );
                  },
                ),
                const SizedBox(height: 16),
                if (error != null) ...[
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                FilledButton.icon(
                  onPressed: busy ? null : save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(
                    busy
                        ? '서버에 저장 중…'
                        : widget.existing == null
                        ? '확인하고 저장'
                        : '수정 저장',
                  ),
                ),
              ],
            ),
          ),
          if (widget.photo.isNotEmpty) ...[
            const SizedBox(height: 16),
            ScenePhoto(photo: widget.photo),
          ],
        ],
      ),
    ),
  );
}
