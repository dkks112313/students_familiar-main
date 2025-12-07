import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/app_themes.dart';

// Сторінка налаштувань застосунку
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<MainAppState>();

    final primary = Theme.of(context).primaryColor;
    final secondary = Theme.of(context).secondaryHeaderColor;

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: const EdgeInsets.only(top: 10, bottom: 110),
        children: [

          // Заголовок сторінки
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                "Налаштування",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ),
          ),

          // Оформлення
          _settingsBlock(
            color: secondary,
            title: "Оформлення",
            children: [
              _themeSelector(context),

              _switchRow(
                context,
                label: "Анімації",
                value: app.animationsEnabled,
                onChanged: (v) => app.setAnimationsEnabled(v),
              ),

              _sliderRow(
                context,
                label: "Розмір тексту",
                value: app.textScale,
                onChanged: (v) => app.setTextScale(v),
              ),
            ],
          ),

          // Скидання налаштувань
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => app.resetSettings(),
              child: const Text(
                "Скинути до стандартних",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),

        ],
      ),
    );
  }

  // Блок налаштувань з заголовком
  Widget _settingsBlock({
    required Color color,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ...children,
        ],
      ),
    );
  }

  
  // Віджети налаштувань
  Widget _switchRow(
    BuildContext context, {
    required String label,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Theme.of(context).primaryColor,
        ),
      ],
    );
  }

  // Рядок з повзунком
  Widget _sliderRow(
    BuildContext context, {
    required String label,
    required double value,
    required Function(double) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(label, style: const TextStyle(color: Colors.white)),

        Slider(
          value: value,
          min: 0.8,
          max: 1.4,
          divisions: 6,
          label: value.toStringAsFixed(1),
          onChanged: onChanged,
          activeColor: Colors.white,
          inactiveColor: Colors.white38,
        ),
      ],
    );
  }

  // Селектор теми застосунку
  Widget _themeSelector(BuildContext context) {
    final app = context.watch<MainAppState>();
    final primary = Theme.of(context).primaryColor;
    final secondary = Theme.of(context).secondaryHeaderColor;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: secondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Тема застосунку",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: AppThemeStyle.values.map((style) {
              final cfg = appThemes[style]!;
              final isActive = app.currentTheme == style;

              return GestureDetector(
                onTap: () {
                  app.setTheme(style);
                },
                child: Container(
                  width: 90,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isActive ? cfg.primary : Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isActive ? Colors.white : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.palette, size: 28, color: Colors.white),
                      const SizedBox(height: 6),
                      Text(
                        style.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }



}
