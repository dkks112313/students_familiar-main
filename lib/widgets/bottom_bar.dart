import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/app_themes.dart';

// Нижня панель навігації з центральною іконкою
class BottomBar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const BottomBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<BottomBar> createState() => _BottomBarState();
}

// Стан нижньої панелі навігації
class _BottomBarState extends State<BottomBar> {
  @override
  Widget build(BuildContext context) {
    final barColor = Theme.of(context).primaryColor;
    final app = context.watch<MainAppState>();
    final cfg = appThemes[app.currentTheme]!;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          height: 90,
          decoration: BoxDecoration(color: barColor),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _IconCircle(
                      asset: 'assets/icons/Schedule.png',
                      isSelected: widget.selectedIndex == 0,
                      onTap: () => widget.onItemSelected(0),
                    ),
                    _IconCircle(
                      asset: 'assets/icons/Todo.png',
                      isSelected: widget.selectedIndex == 1,
                      onTap: () => widget.onItemSelected(1),
                    ),
                    const SizedBox(width: 70),
                    _IconCircle(
                      asset: 'assets/icons/Notes.png',
                      isSelected: widget.selectedIndex == 2,
                      onTap: () => widget.onItemSelected(2),
                    ),
                    _IconCircle(
                      asset: 'assets/icons/Subjects.png',
                      isSelected: widget.selectedIndex == 3,
                      onTap: () => widget.onItemSelected(3),
                    ),
                  ],
                ),
              ),
              
              // Центральна велика іконка
              Positioned(
                top: -40,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: barColor,
                    border: Border.all(width: 4, color: Colors.white),
                  ),
                  child: ClipOval(
                    child: Transform.scale(
                      scale: 0.95,
                      child: Image.asset(
                        cfg.bottomIconAsset,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Компонент іконки в колі
class _IconCircle extends StatelessWidget {
  final String asset;
  final bool isSelected;
  final VoidCallback onTap;

  const _IconCircle({
    required this.asset,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? Colors.white.withOpacity(0.3) : Theme.of(context).primaryColor,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset(
            asset,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}