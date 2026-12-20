import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models.dart';
import '../widgets.dart';
import 'item_form.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  final picker = ImagePicker();
  bool busy = false;
  bool analyzing = false;
  String? error;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      recoverPhoto();
    }
  }

  Future<void> recoverPhoto() async {
    try {
      final response = await picker.retrieveLostData();
      final files = response.files;
      if (mounted && files != null && files.isNotEmpty) {
        await usePhoto(files.first);
      }
    } catch (_) {
      if (mounted) setState(() => error = '사진을 다시 선택해 주세요.');
    }
  }

  Future<void> usePhoto(XFile source) async {
    if (await source.length() > 1500000) {
      throw const FormatException('photo size');
    }
    final bytes = await source.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 60);
    try {
      final frame = await codec.getNextFrame();
      frame.image.dispose();
    } finally {
      codec.dispose();
    }
    if (mounted) await openForm(base64Encode(bytes));
  }

  Future<void> pick(ImageSource source) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final file = await picker.pickImage(
        source: source,
        maxWidth: 1000,
        imageQuality: 75,
      );
      if (file != null && mounted) await usePhoto(file);
    } catch (_) {
      if (mounted) setState(() => error = '열 수 있는 1.5 MB 이하의 사진을 선택해 주세요.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> sample() async {
    if (busy) return;
    setState(() {
      busy = true;
      analyzing = true;
      error = null;
    });
    await Future<void>.delayed(const Duration(seconds: 5));
    if (!mounted) return;
    setState(() {
      busy = false;
      analyzing = false;
    });
    await openForm(ItemDraft.samplePhoto, suggestion: true);
  }

  Future<void> openForm(String photo, {bool suggestion = false}) =>
      Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => ItemForm(photo: photo, suggestion: suggestion),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('사진으로 기록')),
    body: ContentPage(
      children: [
        heading('물건이 있는 곳을 담아요', size: 27),
        const SizedBox(height: 8),
        const Text('사진을 고른 뒤 물건 이름과 위치를 확인해요.'),
        const SizedBox(height: 16),
        const ScenePhoto(),
        const SizedBox(height: 16),
        if (error != null) ...[
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 8),
        ],
        FilledButton.icon(
          onPressed: busy ? null : () => pick(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('앨범에서 선택'),
        ),
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
          OutlinedButton.icon(
            onPressed: busy ? null : () => pick(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('카메라로 찍기'),
          ),
        OutlinedButton.icon(
          onPressed: busy ? null : sample,
          icon: const Icon(Icons.auto_awesome_outlined),
          label: const Text('예시 사진으로 시작'),
        ),
        const Text(
          '예시 사진은 AI 생성 이미지입니다. 예시 AI 후보만 미리 준비되어 있어요.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        if (analyzing) ...[
          const SizedBox(height: 14),
          const LinearProgressIndicator(),
          const Text('미리 준비한 AI 후보를 불러오는 중…'),
        ],
      ],
    ),
  );
}
