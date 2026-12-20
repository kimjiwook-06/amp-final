import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/item_repository.dart';
import 'screens/a_list_screen.dart';
import 'viewmodels/items_model.dart';

void main() => runApp(const EodiApp());

class EodiApp extends StatelessWidget {
  const EodiApp({super.key, this.repository});
  final ItemRepository? repository;

  @override
  Widget build(BuildContext context) => Provider<ItemRepository>(
    create: (_) => repository ?? JsonItemRepository(),
    dispose: (_, value) {
      if (repository == null && value is JsonItemRepository) value.close();
    },
    child: ChangeNotifierProvider(
      create: (context) => ItemsModel(context.read<ItemRepository>()),
      child: MaterialApp(
        title: '어디 뒀지?',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'NotoSansKR',
          scaffoldBackgroundColor: const Color(0xFFF7F8F4),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF275C48),
            primary: const Color(0xFF275C48),
            surface: const Color(0xFFF7F8F4),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        home: const FindHome(),
      ),
    ),
  );
}
