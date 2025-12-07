import 'package:flutter/material.dart';

// Сервіс для показу внутрішньозастосункових сповіщень
class InAppNotifier {
  static OverlayEntry? _entry;

  // Показати сповіщення
  static void show(
    BuildContext context, {
    required String message,
    Color bg = Colors.black87,
    Duration duration = const Duration(seconds: 2),
  }) {
    hide();

    final overlay = Overlay.of(context);

    _entry = OverlayEntry(
      builder: (_) => Positioned(
        top: 5,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );

    overlay.insert(_entry!);

    Future.delayed(duration, () => hide());
  }

  // Сховати сповіщення
  static void hide() {
    _entry?.remove();
    _entry = null;
  }
}
