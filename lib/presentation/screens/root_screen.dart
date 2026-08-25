import 'dart:async';

import 'package:flutter/material.dart';
import '../../domain/connection/connection_status.dart';
import '../../domain/device/device_action.dart';
import '../app_model.dart';
import '../localization/l10n.dart';
import '../theme/app_theme.dart';

final class RootScreen extends StatefulWidget {
  const RootScreen({required this.model, super.key});
  final AppModel model;
  @override
  State<RootScreen> createState() => _RootScreenState();
}

final class _RootScreenState extends State<RootScreen> {
  int index = 0;
  _RigView rigView = _RigView.overview;

  void _selectController() {
    setState(() => rigView = _RigView.controllers);
    if (!widget.model.scanningController) {
      unawaited(widget.model.scanControllers());
    }
  }

  void _selectAmplifier() {
    setState(() => rigView = _RigView.amplifiers);
    if (!widget.model.scanningDevice) {
      unawaited(widget.model.scanDevices());
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        leading: index == 0 && rigView == _RigView.overview
            ? null
            : IconButton(
                onPressed: () => setState(() {
                  index = 0;
                  rigView = _RigView.overview;
                }),
                icon: const Icon(Icons.arrow_back),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              ),
        title: Text(
          context.l10n.appTitle,
        ),
        actions: index == 0 && rigView != _RigView.overview
            ? const <Widget>[
                Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Icon(
                    Icons.bluetooth_searching,
                    color: SonicLuxe.primary,
                  ),
                ),
              ]
            : null,
      ),
      body: IndexedStack(
        index: index,
        children: <Widget>[
          switch (rigView) {
            _RigView.overview => _Home(
              model: widget.model,
              onSelectController: _selectController,
              onSelectAmplifier: _selectAmplifier,
            ),
            _RigView.controllers => _ControllerSelection(model: widget.model),
            _RigView.amplifiers => _AmplifierSelection(model: widget.model),
          },
          _Mappings(model: widget.model),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (value) => setState(() => index = value),
            destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.settings_input_hdmi_outlined),
            selectedIcon: const Icon(Icons.settings_input_hdmi),
            label: 'Rig',
          ),
          NavigationDestination(
            icon: const Icon(Icons.equalizer_outlined),
            selectedIcon: const Icon(Icons.equalizer),
            label: 'Presets',
          ),
            ],
          ),
        ),
      ),
    ),
  );
}

enum _RigView { overview, controllers, amplifiers }

final class _Home extends StatelessWidget {
  const _Home({
    required this.model,
    required this.onSelectController,
    required this.onSelectAmplifier,
  });
  final AppModel model;
  final VoidCallback onSelectController;
  final VoidCallback onSelectAmplifier;
  @override
  Widget build(BuildContext context) {
    final bool ready = model.bridgeStatus == BridgeStatus.ready;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Text(
          ready ? context.l10n.ready : context.l10n.welcome,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          ready ? context.l10n.about : context.l10n.welcomeBody,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),
        _StatusCard(
          label: context.l10n.controller,
          name: model.selectedController?.name ?? 'M-VAVE Chocolate Plus',
          status: model.controllerStatus,
          disconnectedAction: 'FIND CONTROLLER',
          onPressed: onSelectController,
        ),
        const SizedBox(height: 16),
        _StatusCard(
          label: context.l10n.device,
          name: model.selectedDevice?.name ?? 'Positive Grid Spark GO',
          status: model.deviceStatus,
          disconnectedAction: 'FIND AMPLIFIER',
          onPressed: onSelectAmplifier,
        ),
        const SizedBox(height: 24),
        _BridgePanel(ready: ready),
      ],
    );
  }
}

final class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.label,
    required this.name,
    required this.status,
    required this.disconnectedAction,
    required this.onPressed,
  });
  final String label;
  final String name;
  final ConnectionStatus status;
  final String disconnectedAction;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final bool connected = status == ConnectionStatus.connected;
    final String statusText = switch (status) {
      ConnectionStatus.connected => context.l10n.connected,
      ConnectionStatus.connecting ||
      ConnectionStatus.discoveringServices ||
      ConnectionStatus.reconnecting => context.l10n.connecting,
      ConnectionStatus.scanning => context.l10n.scanning,
      _ => context.l10n.disconnected,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SonicLuxe.panelRadius),
        border: Border.all(color: SonicLuxe.outlineVariant),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[SonicLuxe.surfaceHigh, SonicLuxe.surfaceContainer],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                  Text(
                    label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.5,
                      color: SonicLuxe.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: TextStyle(
                      color: connected
                          ? SonicLuxe.primary
                          : SonicLuxe.onSurfaceVariant,
                    ),
                  ),
                    ],
                  ),
                ),
                Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: connected
                    ? SonicLuxe.primary
                    : SonicLuxe.surfaceHighest,
                shape: BoxShape.circle,
                border: Border.all(
                  color: connected
                      ? SonicLuxe.primary
                      : SonicLuxe.outlineVariant,
                ),
                boxShadow: connected
                    ? const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x66f2ca50),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
                ),
              ],
            ),
            if (!connected) ...<Widget>[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onPressed,
                icon: Icon(
                  label == context.l10n.controller
                      ? Icons.bluetooth_searching
                      : Icons.radar,
                ),
                label: Text(disconnectedAction),
              ),
            ] else ...<Widget>[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onPressed,
                  child: const Text('SELECT A DIFFERENT DEVICE'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _ControllerSelection extends StatelessWidget {
  const _ControllerSelection({required this.model});
  final AppModel model;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final double cardWidth = constraints.maxWidth >= 720
          ? (constraints.maxWidth - 56) / 2
          : constraints.maxWidth - 40;
      return ListView(
        key: const ValueKey<String>('controllers'),
        padding: EdgeInsets.symmetric(
          horizontal: constraints.maxWidth >= 720 ? 40 : 20,
          vertical: 24,
        ),
        children: <Widget>[
          Text(
            'Connect Controller',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Select a Bluetooth MIDI foot controller to manage your rig hands-free.',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: SonicLuxe.primary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 32),
          _ScanStatus(
            scanning: model.scanningController,
            label: model.scanningController
                ? 'SCANNING FOR DEVICES…'
                : '${model.controllers.length} DEVICES FOUND',
            onPressed: model.scanningController ? null : model.scanControllers,
          ),
          const SizedBox(height: 28),
          if (model.controllers.isEmpty)
            _EmptyDevicePanel(
              icon: Icons.bluetooth_searching,
              title: 'No controllers discovered yet',
              body:
                  'Power on your controller, enable pairing mode, and tap the scanning status above to search again.',
              onPressed: model.scanningController ? null : model.scanControllers,
            )
          else
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: model.controllers
                  .map(
                    (item) => SizedBox(
                      width: cardWidth,
                      child: _ControllerCard(
                        name: item.name,
                        connected:
                            model.controllerStatus ==
                                ConnectionStatus.connected &&
                            model.selectedController?.id == item.id,
                        onConnect: () => model.connectController(item),
                        onDisconnect: model.disconnectController,
                      ),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 48),
          _HelpPanel(
            title: "Can't find your controller?",
            body:
                'Ensure your device is powered on, in pairing mode, and within Bluetooth range. Some legacy devices may require a wired USB-MIDI connection via a host adapter.',
            action: 'VIEW SUPPORTED HARDWARE GUIDE',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Hardware guide coming soon.')),
            ),
          ),
        ],
      );
    },
  );
}

final class _AmplifierSelection extends StatelessWidget {
  const _AmplifierSelection({required this.model});
  final AppModel model;

  @override
  Widget build(BuildContext context) {
    final target = model.devices.firstOrNull;
    return ListView(
      key: const ValueKey<String>('amplifiers'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        Text('Connect amplifier', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 20),
        _AmplifierHero(
          name: target?.name ?? model.selectedDevice?.name ?? 'Spark GO',
          connected: model.deviceStatus == ConnectionStatus.connected,
          onConnect: model.deviceStatus == ConnectionStatus.connected
              ? model.disconnectDevice
              : target == null
                  ? (model.scanningDevice ? null : model.scanDevices)
                  : () => model.connectDevice(target),
          hasTarget: target != null,
        ),
        const SizedBox(height: 32),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Nearby amplifiers',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton.filledTonal(
              onPressed: model.scanningDevice ? null : model.scanDevices,
              icon: model.scanningDevice
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.radar),
              tooltip: context.l10n.scanDevice,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (model.devices.isEmpty)
          Text(
            'No nearby amplifiers found. Tap scan to search again.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          )
        else
          ...model.devices.indexed.map(
            (entry) => _NearbyAmplifier(
              name: entry.$2.name,
              signal: entry.$1 == 0 ? 'Strong' : 'Fair',
              onTap: () => model.connectDevice(entry.$2),
            ),
          ),
      ],
    );
  }
}

final class _ScanStatus extends StatelessWidget {
  const _ScanStatus({required this.scanning, required this.label, this.onPressed});
  final bool scanning;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: SonicLuxe.primary, width: 2),
              boxShadow: scanning
                  ? const <BoxShadow>[
                      BoxShadow(color: Color(0x66d4af37), blurRadius: 10),
                    ]
                  : null,
            ),
            child: scanning
                ? const Padding(
                    padding: EdgeInsets.all(2),
                    child: CircularProgressIndicator(strokeWidth: 1.5),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: SonicLuxe.primary,
                letterSpacing: 1.1,
              ),
            ),
          ),
          if (!scanning)
            const Icon(Icons.refresh, size: 18, color: SonicLuxe.primary),
        ],
      ),
    ),
  );
}

final class _ControllerCard extends StatefulWidget {
  const _ControllerCard({
    required this.name,
    required this.connected,
    required this.onConnect,
    required this.onDisconnect,
  });
  final String name;
  final bool connected;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;

  @override
  State<_ControllerCard> createState() => _ControllerCardState();
}

final class _ControllerCardState extends State<_ControllerCard> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => pressed = true),
    onTapCancel: () => setState(() => pressed = false),
    onTapUp: (_) => setState(() => pressed = false),
    child: AnimatedScale(
      scale: pressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 100),
      child: Card(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xff1e1e1e), Color(0xff151515)],
            ),
            border: Border.all(color: const Color(0x0dffffff)),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x4d000000),
                offset: Offset(4, 4),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const _GearIcon(icon: Icons.grid_on_rounded, size: 64),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          widget.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: <Widget>[
                            _StatusDot(active: widget.connected),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                widget.connected
                                    ? 'Connected'
                                    : 'Available to connect',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      SonicLuxe.primary,
                      SonicLuxe.primaryContainer,
                    ],
                  ),
                ),
                child: FilledButton(
                  onPressed: widget.connected
                      ? widget.onDisconnect
                      : widget.onConnect,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(widget.connected ? 'DISCONNECT' : 'CONNECT'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

final class _AmplifierHero extends StatelessWidget {
  const _AmplifierHero({
    required this.name,
    required this.connected,
    required this.onConnect,
    required this.hasTarget,
  });
  final String name;
  final bool connected;
  final VoidCallback? onConnect;
  final bool hasTarget;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AspectRatio(
          aspectRatio: 1.55,
          child: Image.asset('assets/images/sonic_luxe_amp.png', fit: BoxFit.cover),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(Icons.bluetooth, color: SonicLuxe.primary),
                  const SizedBox(width: 8),
                  Text(
                    connected ? 'CONNECTED' : 'READY TO CONNECT',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: SonicLuxe.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Compact, portable tone for practice, recording, and wherever the session takes you.',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onConnect,
                icon: Icon(connected
                    ? Icons.bluetooth_disabled
                    : hasTarget
                        ? Icons.bluetooth_connected
                        : Icons.radar),
                label: Text(connected
                    ? 'DISCONNECT'
                    : hasTarget
                        ? 'CONNECT NOW'
                        : 'SCAN FOR AMPLIFIERS'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

final class _NearbyAmplifier extends StatelessWidget {
  const _NearbyAmplifier({required this.name, required this.signal, required this.onTap});
  final String name;
  final String signal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 4),
    leading: const _GearIcon(icon: Icons.speaker_rounded),
    title: Text(name),
    subtitle: Text('$signal signal'),
    trailing: const Icon(Icons.chevron_right, color: SonicLuxe.primary),
    onTap: onTap,
  );
}

final class _GearIcon extends StatelessWidget {
  const _GearIcon({required this.icon, this.size = 48});
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: SonicLuxe.surfaceHigh,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: SonicLuxe.outlineVariant),
    ),
    child: Icon(icon, color: SonicLuxe.primary),
  );
}

final class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: active ? SonicLuxe.primary : const Color(0xff10b981),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: (active ? SonicLuxe.primary : const Color(0xff10b981))
              .withValues(alpha: 0.5),
          blurRadius: 8,
        ),
      ],
    ),
  );
}

final class _EmptyDevicePanel extends StatelessWidget {
  const _EmptyDevicePanel({
    required this.icon,
    required this.title,
    required this.body,
    this.onPressed,
  });
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: <Widget>[
          _GearIcon(icon: icon),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.radar),
            label: const Text('SCAN FOR DEVICES'),
          ),
        ],
      ),
    ),
  );
}

final class _HelpPanel extends StatelessWidget {
  const _HelpPanel({required this.title, required this.body, required this.action, required this.onPressed});
  final String title;
  final String body;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: SonicLuxe.surfaceLow,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0x1affffff)),
    ),
    child: Column(
      children: <Widget>[
        const _GearIcon(icon: Icons.help_center_outlined, size: 96),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: SonicLuxe.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: onPressed, child: Text(action)),
        ),
      ],
    ),
  );
}

final class _Mappings extends StatelessWidget {
  const _Mappings({required this.model});
  final AppModel model;
  @override
  Widget build(BuildContext context) {
    final List<SelectPreset> actions = List<SelectPreset>.generate(
      4,
      (int preset) => SelectPreset(preset),
    );
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.05,
      ),
      itemCount: actions.length,
      itemBuilder: (BuildContext context, int index) {
        final SelectPreset action = actions[index];
        final String? signature = model.dependencies.mapper.mappings.entries
            .where((e) => e.value == action.key)
            .firstOrNull
            ?.key;
        final bool learning =
            model.dependencies.bridge.learningAction?.key == action.key;
        return FilledButton(
          onPressed: () => model.learn(action),
          style: FilledButton.styleFrom(
            backgroundColor: learning
                ? SonicLuxe.primaryContainer
                : SonicLuxe.surfaceContainer,
            foregroundColor: learning
                ? const Color(0xff241a00)
                : SonicLuxe.onSurface,
            side: BorderSide(
              color: learning
                  ? SonicLuxe.primary
                  : SonicLuxe.outlineVariant,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SonicLuxe.panelRadius),
            ),
            padding: const EdgeInsets.all(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                learning ? Icons.hearing : Icons.radio_button_checked,
                size: 30,
              ),
              const SizedBox(height: 12),
              Text(
                '${context.l10n.preset} ${index + 1}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                learning
                    ? context.l10n.learning
                    : signature ?? context.l10n.tapToLearn,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

final class _BridgePanel extends StatelessWidget {
  const _BridgePanel({required this.ready});
  final bool ready;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(SonicLuxe.panelRadius),
      border: Border.all(
        color: ready ? SonicLuxe.primaryContainer : SonicLuxe.outlineVariant,
      ),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: ready
            ? const <Color>[Color(0xffe7bd3f), SonicLuxe.primaryContainer]
            : const <Color>[
                SonicLuxe.surfaceHigh,
                SonicLuxe.surfaceContainer,
              ],
      ),
      boxShadow: ready
          ? const <BoxShadow>[
              BoxShadow(color: Color(0x33d4af37), blurRadius: 18),
            ]
          : null,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          ready ? Icons.link : Icons.link_off,
          color: ready ? const Color(0xff241a00) : SonicLuxe.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            '${context.l10n.bridge.toUpperCase()}  •  ${(ready ? context.l10n.ready : context.l10n.notReady).toUpperCase()}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: ready
                  ? const Color(0xff241a00)
                  : SonicLuxe.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}
