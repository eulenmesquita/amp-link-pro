import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

@immutable
final class RigHubFootswitch {
  const RigHubFootswitch({
    required this.switchLabel,
    required this.actionLabel,
    this.active = false,
  });

  final String switchLabel;
  final String actionLabel;
  final bool active;
}

/// Native rendering of the Stitch "Rig Hub Dashboard" screen body.
final class RigHubDashboard extends StatelessWidget {
  const RigHubDashboard({
    required this.currentPreset,
    required this.controllerName,
    required this.amplifierName,
    required this.footswitches,
    required this.midiConnected,
    required this.amplifierConnected,
    required this.onOpenPresetLibrary,
    required this.onOpenController,
    required this.onOpenAmplifier,
    required this.onEditFootswitches,
    super.key,
  });

  final String currentPreset;
  final String controllerName;
  final String amplifierName;
  final List<RigHubFootswitch> footswitches;
  final bool midiConnected;
  final bool amplifierConnected;
  final VoidCallback onOpenPresetLibrary;
  final VoidCallback onOpenController;
  final VoidCallback onOpenAmplifier;
  final VoidCallback onEditFootswitches;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return ListView(
      key: const ValueKey<String>('rig-hub-dashboard'),
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.mobileMargin,
        tokens.spacing.gutter,
        tokens.spacing.mobileMargin,
        120,
      ),
      children: <Widget>[
        _CurrentPresetPanel(
          preset: currentPreset,
          onOpenLibrary: onOpenPresetLibrary,
        ),
        SizedBox(height: tokens.spacing.large),
        _SignalChainPanel(
          controllerName: controllerName,
          amplifierName: amplifierName,
          amplifierConnected: amplifierConnected,
          onOpenController: onOpenController,
          onOpenAmplifier: onOpenAmplifier,
        ),
        SizedBox(height: tokens.spacing.large),
        _FootswitchMappingPanel(
          footswitches: footswitches,
          onEdit: onEditFootswitches,
        ),
        SizedBox(height: tokens.spacing.large),
        _ConnectivityPanel(
          midiConnected: midiConnected,
          amplifierConnected: amplifierConnected,
        ),
      ],
    );
  }
}

final class _CurrentPresetPanel extends StatelessWidget {
  const _CurrentPresetPanel({
    required this.preset,
    required this.onOpenLibrary,
  });

  final String preset;
  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return _HardwarePanel(
      key: const ValueKey<String>('current-preset-panel'),
      padding: EdgeInsets.all(tokens.spacing.large),
      sheen: true,
      child: Column(
        children: <Widget>[
          Text(
            'CURRENT PRESET',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: tokens.colors.secondaryText,
              letterSpacing: 0.7,
            ),
          ),
          SizedBox(height: tokens.spacing.compact),
          Text(
            preset.toUpperCase(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: tokens.colors.brushedGold,
              shadows: const <Shadow>[
                Shadow(
                  color: Color(0xcc000000),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.spacing.large),
          _GoldPillButton(
            onPressed: onOpenLibrary,
            icon: Icons.library_music_outlined,
            label: 'Preset Library',
          ),
        ],
      ),
    );
  }
}

final class _SignalChainPanel extends StatelessWidget {
  const _SignalChainPanel({
    required this.controllerName,
    required this.amplifierName,
    required this.amplifierConnected,
    required this.onOpenController,
    required this.onOpenAmplifier,
  });

  final String controllerName;
  final String amplifierName;
  final bool amplifierConnected;
  final VoidCallback onOpenController;
  final VoidCallback onOpenAmplifier;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return _HardwarePanel(
      key: const ValueKey<String>('signal-chain-panel'),
      padding: EdgeInsets.all(tokens.spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _PanelHeading(icon: Icons.route, label: 'Signal Chain'),
          SizedBox(height: tokens.spacing.large),
          SizedBox(
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Positioned(
                  left: 32,
                  right: 32,
                  top: 51,
                  child: Container(
                    height: 2,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          Color(0xff121212),
                          Color(0xffd4af37),
                          Color(0xff121212),
                        ],
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(color: Color(0x99d4af37), blurRadius: 8),
                      ],
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _SignalNode(
                      label: controllerName,
                      icon: Icons.keyboard_alt_outlined,
                      active: false,
                      onPressed: onOpenController,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: tokens.colors.canvas,
                        borderRadius: BorderRadius.circular(tokens.radii.full),
                        border: Border.all(
                          color: tokens.colors.brushedGold.withValues(
                            alpha: 0.3,
                          ),
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_forward,
                        size: 24,
                        color: tokens.colors.brushedGold,
                      ),
                    ),
                    _SignalNode(
                      label: amplifierName,
                      icon: amplifierConnected
                          ? Icons.speaker
                          : Icons.speaker_outlined,
                      active: amplifierConnected,
                      onPressed: onOpenAmplifier,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _SignalNode extends StatelessWidget {
  const _SignalNode({
    required this.label,
    required this.icon,
    required this.active,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final Color foreground = active
        ? tokens.colors.brushedGold
        : tokens.colors.secondaryText;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(tokens.radii.control),
        child: Container(
          width: 80,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: tokens.colors.surfaceElevated,
            borderRadius: BorderRadius.circular(tokens.radii.control),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: tokens.colors.surfaceHigh,
                  borderRadius: BorderRadius.circular(tokens.radii.control),
                  border: Border.all(
                    color: active
                        ? tokens.colors.brushedGold
                        : tokens.colors.outlineVariant,
                    width: active ? 2 : 1,
                  ),
                  boxShadow: active ? tokens.effects.hardwareGlow : null,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 30, color: foreground),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _FootswitchMappingPanel extends StatelessWidget {
  const _FootswitchMappingPanel({
    required this.footswitches,
    required this.onEdit,
  });

  final List<RigHubFootswitch> footswitches;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return _HardwarePanel(
      key: const ValueKey<String>('footswitch-mapping-panel'),
      padding: EdgeInsets.all(tokens.spacing.large),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: _PanelHeading(
                  icon: Icons.grid_view_rounded,
                  label: 'Footswitch Mapping',
                ),
              ),
              Tooltip(
                message: 'Edit footswitch mapping',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onEdit,
                  child: SizedBox.square(
                    dimension: 28,
                    child: Icon(
                      Icons.edit_outlined,
                      size: 24,
                      color: tokens.colors.secondaryText,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.large),
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: 108,
            ),
            itemCount: footswitches.length,
            itemBuilder: (BuildContext context, int index) =>
                _FootswitchTile(footswitch: footswitches[index]),
          ),
        ],
      ),
    );
  }
}

final class _FootswitchTile extends StatelessWidget {
  const _FootswitchTile({required this.footswitch});

  final RigHubFootswitch footswitch;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final Color foreground = footswitch.active
        ? tokens.colors.primaryText
        : tokens.colors.secondaryText;
    return DecoratedBox(
      key: ValueKey<String>('footswitch-${footswitch.switchLabel}'),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceHigh,
        borderRadius: BorderRadius.circular(tokens.radii.control),
        border: Border.all(
          color: footswitch.active
              ? tokens.colors.brushedGold
              : tokens.colors.panelBorder,
        ),
        boxShadow: footswitch.active
            ? const <BoxShadow>[
                BoxShadow(color: Color(0x66d4af37), blurRadius: 12),
              ]
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x4d000000),
                  offset: Offset(0, 4),
                  blurRadius: 6,
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: footswitch.active
                    ? tokens.colors.signalRed
                    : tokens.colors.canvas,
                shape: BoxShape.circle,
                border: footswitch.active
                    ? null
                    : Border.all(color: tokens.colors.outlineVariant),
                boxShadow: footswitch.active
                    ? const <BoxShadow>[
                        BoxShadow(color: Color(0xcce02020), blurRadius: 8),
                      ]
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              footswitch.switchLabel,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              footswitch.actionLabel.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: footswitch.active
                    ? tokens.colors.brushedGold
                    : tokens.colors.secondaryText,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _ConnectivityPanel extends StatelessWidget {
  const _ConnectivityPanel({
    required this.midiConnected,
    required this.amplifierConnected,
  });

  final bool midiConnected;
  final bool amplifierConnected;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return _HardwarePanel(
      key: const ValueKey<String>('connectivity-panel'),
      color: tokens.colors.surfaceHigh,
      padding: EdgeInsets.all(tokens.spacing.gutter),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          _ConnectionIndicator(
            connected: midiConnected,
            connectedLabel: 'MIDI Active',
            disconnectedLabel: 'MIDI Inactive',
          ),
          _ConnectionIndicator(
            connected: amplifierConnected,
            connectedLabel: 'Amp Connected',
            disconnectedLabel: 'Amp Disconnected',
          ),
        ],
      ),
    );
  }
}

final class _ConnectionIndicator extends StatelessWidget {
  const _ConnectionIndicator({
    required this.connected,
    required this.connectedLabel,
    required this.disconnectedLabel,
  });

  final bool connected;
  final String connectedLabel;
  final String disconnectedLabel;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: connected
                ? tokens.colors.available
                : tokens.colors.surfaceHighest,
            shape: BoxShape.circle,
            border: connected
                ? null
                : Border.all(color: tokens.colors.outlineVariant),
            boxShadow: connected
                ? const <BoxShadow>[
                    BoxShadow(color: Color(0xcc10b981), blurRadius: 6),
                  ]
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          connected ? connectedLabel : disconnectedLabel,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: connected
                ? tokens.colors.primaryText
                : tokens.colors.secondaryText,
          ),
        ),
      ],
    );
  }
}

final class _PanelHeading extends StatelessWidget {
  const _PanelHeading({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 24, color: tokens.colors.brushedGold),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}

final class _HardwarePanel extends StatelessWidget {
  const _HardwarePanel({
    required this.padding,
    required this.child,
    this.color,
    this.sheen = false,
    super.key,
  });

  final EdgeInsetsGeometry padding;
  final Widget child;
  final Color? color;
  final bool sheen;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final BorderRadius borderRadius = BorderRadius.circular(tokens.radii.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? tokens.colors.surfaceElevated,
        borderRadius: borderRadius,
        border: Border.all(color: tokens.colors.panelBorder),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x4d000000),
            offset: Offset(0, 4),
            blurRadius: 6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: <Widget>[
            if (sheen)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: tokens.gradients.sheen),
                ),
              ),
            const Positioned(
              top: 0,
              left: 12,
              right: 12,
              child: ColoredBox(
                color: Color(0x1affffff),
                child: SizedBox(height: 1),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

final class _GoldPillButton extends StatefulWidget {
  const _GoldPillButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  @override
  State<_GoldPillButton> createState() => _GoldPillButtonState();
}

final class _GoldPillButtonState extends State<_GoldPillButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => pressed = true),
        onTapCancel: () => setState(() => pressed = false),
        onTapUp: (_) {
          setState(() => pressed = false);
          widget.onPressed();
        },
        child: AnimatedScale(
          scale: pressed ? tokens.motion.pressedScale : 1,
          duration: tokens.motion.fast,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              gradient: pressed
                  ? tokens.gradients.primaryButtonPressed
                  : tokens.gradients.majorAction,
              borderRadius: BorderRadius.circular(tokens.radii.full),
              boxShadow: tokens.effects.primaryButton,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(widget.icon, size: 20, color: Colors.black),
                const SizedBox(width: 8),
                Text(
                  widget.label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: Colors.black),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
