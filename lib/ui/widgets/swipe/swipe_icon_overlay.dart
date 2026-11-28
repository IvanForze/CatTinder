import 'package:material_ui/material_ui.dart';

class SwipeIconOverlay extends StatelessWidget {
  final double progress;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const SwipeIconOverlay({
    super.key,
    required this.progress,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final eased = Curves.easeOutCubic.transform(progress);
    final scale = 0.65 + (0.4 * eased);

    return IgnorePointer(
      child: Center(
        child: Opacity(
          opacity: (eased * 0.92).clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: backgroundColor.withValues(alpha: 0.9),
              ),
              child: Icon(icon, color: iconColor, size: 46),
            ),
          ),
        ),
      ),
    );
  }
}
