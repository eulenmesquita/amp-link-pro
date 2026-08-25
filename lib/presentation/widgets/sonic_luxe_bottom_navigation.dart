import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

@immutable
final class SonicLuxeNavigationDestination {
  const SonicLuxeNavigationDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

final class SonicLuxeBottomNavigation extends StatelessWidget {
  const SonicLuxeBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    this.surfaceOpacity = 0.7,
    this.roundedTop = true,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<SonicLuxeNavigationDestination> destinations;
  final double surfaceOpacity;
  final bool roundedTop;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final double bottomPadding = math.max(
      tokens.spacing.large,
      MediaQuery.paddingOf(context).bottom,
    );
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(roundedTop ? tokens.radii.card : 0),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: tokens.effects.glassBlur,
          sigmaY: tokens.effects.glassBlur,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.colors.surface.withValues(alpha: surfaceOpacity),
            border: Border(
              top: BorderSide(color: tokens.colors.panelBorder),
              bottom: BorderSide(color: tokens.colors.glassBottomBorder),
            ),
            boxShadow: tokens.effects.glass,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: destinations.indexed
                  .map(
                    (entry) => Expanded(
                      child: _NavigationItem(
                        destination: entry.$2,
                        selected: entry.$1 == selectedIndex,
                        onPressed: () => onDestinationSelected(entry.$1),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ),
      ),
    );
  }
}

final class _NavigationItem extends StatefulWidget {
  const _NavigationItem({
    required this.destination,
    required this.selected,
    required this.onPressed,
  });

  final SonicLuxeNavigationDestination destination;
  final bool selected;
  final VoidCallback onPressed;

  @override
  State<_NavigationItem> createState() => _NavigationItemState();
}

final class _NavigationItemState extends State<_NavigationItem> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final Color foreground = widget.selected
        ? tokens.colors.primary
        : tokens.colors.secondaryText;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => pressed = true),
        onTapCancel: () => setState(() => pressed = false),
        onTapUp: (_) {
          setState(() => pressed = false);
          widget.onPressed();
        },
        child: AnimatedScale(
          scale: pressed ? tokens.motion.navigationPressedScale : 1,
          duration: tokens.motion.fast,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: widget.selected ? const Color(0x0dffffff) : null,
                borderRadius: BorderRadius.circular(tokens.radii.card),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    widget.selected
                        ? widget.destination.selectedIcon
                        : widget.destination.icon,
                    size: 24,
                    color: foreground,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.destination.label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: widget.selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
