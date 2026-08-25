import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum ControllerSelectionDeviceState { available, connected, outOfRange }

enum ControllerSelectionIcon { pedalboard, keyboard, expression }

@immutable
final class ControllerSelectionDevice {
  const ControllerSelectionDevice({
    required this.id,
    required this.name,
    required this.state,
    required this.icon,
  });

  final String id;
  final String name;
  final ControllerSelectionDeviceState state;
  final ControllerSelectionIcon icon;
}

/// Native Flutter implementation of the Stitch “Controller Selection” screen.
///
/// Discovery and connection decisions stay with the caller. This widget only
/// maps presentation state to the visual states defined by Stitch.
final class ControllerSelectionScreen extends StatelessWidget {
  const ControllerSelectionScreen({
    required this.devices,
    required this.scanning,
    required this.onScan,
    required this.onConnect,
    required this.onDisconnect,
    this.bottomContentPadding = 104,
    super.key,
  });

  final List<ControllerSelectionDevice> devices;
  final bool scanning;
  final VoidCallback onScan;
  final ValueChanged<String> onConnect;
  final ValueChanged<String> onDisconnect;
  final double bottomContentPadding;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints viewport) {
        final double horizontalPadding = viewport.maxWidth >= 720
            ? tokens.spacing.desktopMargin
            : tokens.spacing.mobileMargin;
        return ListView(
          key: const ValueKey<String>('controller-selection'),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            tokens.spacing.large,
            horizontalPadding,
            bottomContentPadding,
          ),
          children: <Widget>[
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: tokens.spacing.maximumContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Connect Controller',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(letterSpacing: -0.6),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select a Bluetooth MIDI foot controller to manage your rig hands-free.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: tokens.colors.secondaryText,
                      ),
                    ),
                    SizedBox(height: tokens.spacing.section),
                    _ScanningStatus(
                      scanning: scanning,
                      deviceCount: devices.length,
                      onScan: onScan,
                    ),
                    SizedBox(height: tokens.spacing.section),
                    LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints content) {
                        final bool useTwoColumns = content.maxWidth >= 720;
                        final double cardWidth = useTwoColumns
                            ? (content.maxWidth - tokens.spacing.gutter) / 2
                            : content.maxWidth;
                        return Wrap(
                          spacing: tokens.spacing.gutter,
                          runSpacing: tokens.spacing.gutter,
                          children: devices
                              .map(
                                (ControllerSelectionDevice device) => SizedBox(
                                  key: ValueKey<String>(
                                    'controller-card-${device.id}',
                                  ),
                                  width: cardWidth,
                                  child: _ControllerDeviceCard(
                                    device: device,
                                    onPressed: switch (device.state) {
                                      ControllerSelectionDeviceState
                                          .available =>
                                        () => onConnect(device.id),
                                      ControllerSelectionDeviceState
                                          .connected =>
                                        () => onDisconnect(device.id),
                                      ControllerSelectionDeviceState
                                          .outOfRange =>
                                        null,
                                    },
                                  ),
                                ),
                              )
                              .toList(growable: false),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

final class _ScanningStatus extends StatefulWidget {
  const _ScanningStatus({
    required this.scanning,
    required this.deviceCount,
    required this.onScan,
  });

  final bool scanning;
  final int deviceCount;
  final VoidCallback onScan;

  @override
  State<_ScanningStatus> createState() => _ScanningStatusState();
}

final class _ScanningStatusState extends State<_ScanningStatus>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.scanning) controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _ScanningStatus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scanning == oldWidget.scanning) return;
    if (widget.scanning) {
      controller.repeat();
    } else {
      controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final String label = widget.scanning
        ? 'SCANNING FOR DEVICES...'
        : '${widget.deviceCount} DEVICES FOUND';
    return Semantics(
      button: !widget.scanning,
      liveRegion: true,
      label: label,
      child: InkWell(
        onTap: widget.scanning ? null : widget.onScan,
        borderRadius: BorderRadius.circular(tokens.radii.control),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: widget.scanning ? 16 : tokens.spacing.minimumHitTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: 16,
                child: Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    if (widget.scanning)
                      AnimatedBuilder(
                        animation: controller,
                        builder: (BuildContext context, Widget? child) {
                          final double progress = Curves.easeOut.transform(
                            controller.value,
                          );
                          return Opacity(
                            opacity: (1 - progress) * 0.3,
                            child: Transform.scale(
                              scale: 1 + progress * 0.7,
                              child: child,
                            ),
                          );
                        },
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: tokens.colors.primary,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: tokens.colors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: tokens.colors.primary.withValues(alpha: 0.8),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ControllerDeviceCard extends StatelessWidget {
  const _ControllerDeviceCard({required this.device, required this.onPressed});

  final ControllerSelectionDevice device;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool unavailable =
        device.state == ControllerSelectionDeviceState.outOfRange;
    return Opacity(
      opacity: unavailable ? context.sonicLuxe.colors.disabledOpacity : 1,
      child: _TactileCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                _DeviceIcon(kind: device.icon),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        device.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      _DeviceStatus(state: device.state),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _GradientActionButton(
              label: device.state == ControllerSelectionDeviceState.connected
                  ? 'Disconnect'
                  : 'Connect',
              onPressed: onPressed,
            ),
          ],
        ),
      ),
    );
  }
}

final class _TactileCard extends StatelessWidget {
  const _TactileCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: tokens.gradients.deviceCard,
        borderRadius: BorderRadius.circular(tokens.radii.card),
        border: Border.all(color: tokens.colors.panelBorder),
        boxShadow: tokens.effects.deviceCard,
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.mobileMargin),
        child: child,
      ),
    );
  }
}

final class _DeviceIcon extends StatelessWidget {
  const _DeviceIcon({required this.kind});

  final ControllerSelectionIcon kind;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final IconData icon = switch (kind) {
      ControllerSelectionIcon.pedalboard => Icons.grid_4x4,
      ControllerSelectionIcon.keyboard => Icons.keyboard_alt_outlined,
      ControllerSelectionIcon.expression => Icons.linear_scale,
    };
    return SizedBox.square(
      dimension: 64,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.surfaceHigh,
          borderRadius: BorderRadius.circular(tokens.radii.control),
          border: Border.all(color: tokens.colors.panelBorder),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: tokens.gradients.sheen,
                borderRadius: BorderRadius.circular(tokens.radii.control),
              ),
            ),
            Icon(icon, size: 30, color: tokens.colors.secondaryText),
          ],
        ),
      ),
    );
  }
}

final class _DeviceStatus extends StatelessWidget {
  const _DeviceStatus({required this.state});

  final ControllerSelectionDeviceState state;

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final (String, Color, List<BoxShadow>) presentation = switch (state) {
      ControllerSelectionDeviceState.available => (
        'Available to connect',
        tokens.colors.available,
        tokens.effects.availableGlow,
      ),
      ControllerSelectionDeviceState.connected => (
        'Connected',
        tokens.colors.primary,
        tokens.effects.activeGlow,
      ),
      ControllerSelectionDeviceState.outOfRange => (
        'Out of range',
        tokens.colors.surfaceHighest,
        const <BoxShadow>[],
      ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: presentation.$2,
            boxShadow: presentation.$3,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            presentation.$1,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: tokens.colors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}

final class _GradientActionButton extends StatefulWidget {
  const _GradientActionButton({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  State<_GradientActionButton> createState() => _GradientActionButtonState();
}

final class _GradientActionButtonState extends State<_GradientActionButton> {
  bool pressed = false;

  void _setPressed(bool value) {
    if (pressed == value || widget.onPressed == null) return;
    setState(() => pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final SonicLuxeTheme tokens = context.sonicLuxe;
    final bool enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTapUp: enabled
            ? (_) {
                _setPressed(false);
                widget.onPressed?.call();
              }
            : null,
        child: AnimatedScale(
          scale: pressed ? tokens.motion.cardPressedScale : 1,
          duration: tokens.motion.fast,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: tokens.motion.fast,
            constraints: BoxConstraints(
              minHeight: tokens.spacing.minimumButtonHeight,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: enabled ? null : tokens.colors.disabledSurface,
              gradient: enabled
                  ? (pressed
                        ? tokens.gradients.primaryButtonPressed
                        : tokens.gradients.primaryButton)
                  : null,
              borderRadius: BorderRadius.circular(tokens.radii.control),
              border: enabled
                  ? null
                  : Border.all(color: tokens.colors.strongBorder),
              boxShadow: enabled ? tokens.effects.primaryButton : null,
            ),
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: enabled
                    ? tokens.colors.canvas
                    : tokens.colors.disabledText,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
