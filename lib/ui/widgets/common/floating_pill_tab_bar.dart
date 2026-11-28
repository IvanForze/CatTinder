import 'package:cattinder/ui/widgets/common/pressable_scale.dart';
import 'package:material_ui/material_ui.dart';

class FloatingPillTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const FloatingPillTabBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final bottomPadding = safeBottom <= 36
        ? (safeBottom - 14).clamp(10.0, 22.0)
        : safeBottom + 4;

    return ColoredBox(
      color: Colors.black,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFF121215),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _PillTabItem(
                  icon: Icons.pets_outlined,
                  selectedIcon: Icons.pets_rounded,
                  label: 'Котики',
                  isSelected: selectedIndex == 0,
                  onTap: () => onSelected(0),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _PillTabItem(
                  icon: Icons.menu_book_outlined,
                  selectedIcon: Icons.menu_book_rounded,
                  label: 'Породы',
                  isSelected: selectedIndex == 1,
                  semanticIdentifier: 'breeds_tab',
                  onTap: () => onSelected(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillTabItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final String? semanticIdentifier;
  final VoidCallback onTap;

  const _PillTabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    this.semanticIdentifier,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected
        ? Colors.white
        : Colors.white.withValues(alpha: 0.65);

    final identifier = semanticIdentifier;
    final itemKey = identifier != null ? Key(identifier) : null;

    return Semantics(
      identifier: semanticIdentifier,
      button: true,
      selected: isSelected,
      label: label,
      child: PressableScale(
        key: itemKey,
        onTap: onTap,
        pressedScale: 0.94,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: foreground,
                size: 22,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
