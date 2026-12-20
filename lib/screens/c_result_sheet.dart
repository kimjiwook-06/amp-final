import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets.dart';

class ItemResult extends StatelessWidget {
  const ItemResult({super.key, required this.item, this.found = false});
  final Item item;
  final bool found;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('기록 완료'),
      automaticallyImplyLeading: false,
    ),
    body: ContentPage(
      children: [
        const SizedBox(height: 45),
        // 성공 응답 뒤에만 등장해 저장 결과를 알려 준다.
        TweenAnimationBuilder<double>(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          tween: Tween(begin: .75, end: 1),
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: const CircleAvatar(
            radius: 47,
            backgroundColor: Color(0xFFE5EFDB),
            child: Icon(Icons.check_rounded, size: 50, color: green),
          ),
        ),
        const SizedBox(height: 24),
        Center(child: heading(found ? '찾은 기록을 남겼어요' : '위치를 저장했어요', size: 28)),
        const SizedBox(height: 24),
        Surface(
          child: Column(
            children: [
              heading(item.name, size: 20),
              const SizedBox(height: 6),
              Text(item.location, textAlign: TextAlign.center),
            ],
          ),
        ),
        const SizedBox(height: 26),
        FilledButton(
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
          child: const Text('물건 찾기로 돌아가기'),
        ),
      ],
    ),
  );
}
