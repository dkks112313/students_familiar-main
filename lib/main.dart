import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'screens/start.dart';

// Точка входу в застосунок
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => MainAppState(),
      child: const RootApp(),
    ),
  );
}

// Кореневий віджет застосунку
class RootApp extends StatelessWidget {
  const RootApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<MainAppState>();
    final theme = app.theme;

    // Повертаємо MaterialApp з налаштуваннями теми та головною сторінкою
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Тема застосунку
      theme: ThemeData(
        primaryColor: theme.primary,
        secondaryHeaderColor: theme.secondary,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: theme.primary,
          foregroundColor: Colors.white,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: theme.primary,
          primary: theme.primary,
          secondary: theme.secondary,
        ),
      ),

      // Масштаб тексту
      builder: (context, child) {
        final scale = app.textScale;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: scale),
          child: child!,
        );
      },

      // Головна сторінка
      home: const StartPage(),
    );
  }
}
