import 'package:flutter/material.dart';

Future<void> showDarkPattern(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const _DarkPatternExample(),
);

class _DarkPatternExample extends StatefulWidget {
  const _DarkPatternExample();

  @override
  State<_DarkPatternExample> createState() => _DarkPatternExampleState();
}

class _DarkPatternExampleState extends State<_DarkPatternExample> {
  bool honest = false;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('다크패턴 예시'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('학습용 비교 · 선택을 저장하거나 데이터를 보내지 않아요.'),
        const SizedBox(height: 14),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: honest,
          onChanged: (value) => setState(() => honest = value),
          title: const Text('정직한 버전으로 보기'),
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            honest ? Icons.check_box_outline_blank : Icons.check_box,
          ),
          title: const Text('선택 알림 받기'),
          subtitle: Text(
            honest ? '기본 해제 · 원하는 경우에만 선택' : '미리 체크된 선택 · 모르는 사이 동의하기 쉬움',
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('닫기'),
      ),
    ],
  );
}
