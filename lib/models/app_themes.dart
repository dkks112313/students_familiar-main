import 'package:flutter/material.dart';

// Конфігурація теми додатку
class AppThemeConfig {
  final Color primary;
  final Color secondary;
  final String bottomIconAsset;

  const AppThemeConfig({
    required this.primary,
    required this.secondary,
    required this.bottomIconAsset,
  });
}

// Перелік доступних стилів тем
enum AppThemeStyle {
  eagle,   
  lynx,    
  lion,    
  snake,   
}

// Мапа тем з їх конфігураціями
final Map<AppThemeStyle, AppThemeConfig> appThemes = {
  AppThemeStyle.eagle: AppThemeConfig(
    primary: const Color(0xFF36566A),
    secondary: const Color(0xFF607D8B),
    bottomIconAsset: "assets/icons/eagle.png",
  ),

  AppThemeStyle.lynx: AppThemeConfig(
    primary: const Color(0xFF8C6535),
    secondary: const Color(0xFFB99852),
    bottomIconAsset: "assets/icons/badger.png",
  ),

  AppThemeStyle.lion: AppThemeConfig(
    primary: const Color(0xFF59150E),
    secondary: const Color(0xFF984029),
    bottomIconAsset: "assets/icons/lion.png",
  ),

  AppThemeStyle.snake: AppThemeConfig(
    primary: const Color(0xFF194035),
    secondary: const Color(0xFF3B694C),
    bottomIconAsset: "assets/icons/snake.png",
  ),
};
