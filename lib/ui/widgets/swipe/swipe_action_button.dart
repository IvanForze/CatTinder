import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class SwipeActionButton extends StatefulWidget {
  final String semanticIdentifier;
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color activeBackgroundColor;
  final Color activeIconColor;
  final double highlightProgress;
  final VoidCallback? onPressed;

  const SwipeActionButton({
    super.key,
    required this.semanticIdentifier,
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.activeBackgroundColor,
    required this.activeIconColor,
    required this.highlightProgress,
    required this.onPressed,
  });

  @override
  State<SwipeActionButton> createState() => _SwipeActionButtonState();
}

class _SwipeActionButtonState extends State<SwipeActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 140),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed == null) return;
    _pressController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _pressController.reverse();
    widget.onPressed?.call();
  }

  void _handleTapCancel() {
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;

    return Semantics(
      identifier: widget.semanticIdentifier,
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: isEnabled ? _handleTapDown : null,
        onTapUp: isEnabled ? _handleTapUp : null,
        onTapCancel: isEnabled ? _handleTapCancel : null,
        child: AnimatedBuilder(
          animation: _pressController,
          builder: (context, _) {
            final combined = math.max(
              widget.highlightProgress,
              _pressController.value,
            );
            final eased = Curves.easeOut.transform(combined);
            final scale = 1.0 + (0.16 * eased);

            final backgroundColor =
                Color.lerp(
                  Colors.black.withValues(alpha: 0.42),
                  widget.activeBackgroundColor,
                  eased,
                ) ??
                Colors.black.withValues(alpha: 0.42);

            final borderColor =
                Color.lerp(
                  Colors.white.withValues(alpha: 0.22),
                  widget.activeBackgroundColor,
                  eased,
                ) ??
                Colors.white.withValues(alpha: 0.22);

            final resolvedIconColor =
                Color.lerp(widget.iconColor, widget.activeIconColor, eased) ??
                widget.iconColor;

            return Opacity(
              opacity: isEnabled ? 1.0 : 0.45,
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: backgroundColor,
                    border: Border.all(color: borderColor, width: 1.2),
                  ),
                  child: Icon(widget.icon, color: resolvedIconColor, size: 30),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
