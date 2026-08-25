import 'dart:async';

import 'package:flutter/material.dart';
import '../../domain/connection/connection_status.dart';
import '../../domain/device/device_action.dart';
import '../app_model.dart';
import '../localization/l10n.dart';
import '../theme/app_theme.dart';
import '../widgets/sonic_luxe_bottom_navigation.dart';
import 'controller_selection_screen.dart';
import 'rig_hub_dashboard.dart';

final class RootScreen extends StatefulWidget {
  const RootScreen({required this.model, super.key});
  final AppModel model;
  @override
  State<RootScreen> createState() => _RootScreenState();
}

final class _RootScreenState extends State<RootScreen> {
  _RootDestination destination = _RootDestination.rig;
  _RigView rigView = _RigView.overview;

  void _selectController() {
    setState(() {
      destination = _RootDestination.rig;
      rigView = _RigView.controllers;
    });
    if (!widget.model.scanningController) {
      unawaited(widget.model.scanControllers());
    }
  }

  void _selectAmplifier() {
    setState(() {
      destination = _RootDestination.rig;
      rigView = _RigView.amplifiers;
    });
    if (!widget.model.scanningDevice) {
      unawaited(widget.model.scanDevices());
    }
  }

  void _selectDestination(int value) {
    final _RootDestination selected = _RootDestination.values[value];
    setState(() {
      destination = selected;
      if (selected == _RootDestination.rig) rigView = _RigView.overview;
    });
    if (selected == _RootDestination.midi && !widget.model.scanningController) {
      unawaited(widget.model.scanControllers());
    }
    if (selected == _RootDestination.amps && !widget.model.scanningDevice) {
      unawaited(widget.model.scanDevices());
    }
  }

  void _selectPresets() => setState(() {
    destination = _RootDestination.presets;
    rigView = _RigView.overview;
  });

  void _returnToRig() => setState(() {
    destination = _RootDestination.rig;
    rigView = _RigView.overview;
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (BuildContext context, Widget? _) {
      final bool rigSubview =
          destination == _RootDestination.rig && rigView != _RigView.overview;
      final bool controllerVisible =
          (destination == _RootDestination.rig &&
              rigView == _RigView.controllers) ||
          destination == _RootDestination.midi;
      final bool amplifierVisible =
          (destination == _RootDestination.rig &&
              rigView == _RigView.amplifiers) ||
          destination == _RootDestination.amps;
      final Widget body = switch (destination) {
        _RootDestination.rig => switch (rigView) {
          _RigView.overview => RigHubDashboard(
            currentPreset: 'SOLO BOOST',
            controllerName: _dashboardControllerName(widget.model),
            amplifierName: _dashboardAmplifierName(widget.model),
            footswitches: const <RigHubFootswitch>[
              RigHubFootswitch(
                switchLabel: 'A',
                actionLabel: 'Drive',
                active: true,
              ),
              RigHubFootswitch(switchLabel: 'B', actionLabel: 'Mod'),
              RigHubFootswitch(switchLabel: 'C', actionLabel: 'Delay'),
              RigHubFootswitch(switchLabel: 'D', actionLabel: 'Reverb'),
            ],
            midiConnected:
                widget.model.controllerStatus == ConnectionStatus.connected,
            amplifierConnected:
                widget.model.deviceStatus == ConnectionStatus.connected,
            onOpenPresetLibrary: _selectPresets,
            onOpenController: _selectController,
            onOpenAmplifier: _selectAmplifier,
            onEditFootswitches: _selectPresets,
          ),
          _RigView.controllers => _ControllerSelection(model: widget.model),
          _RigView.amplifiers => _AmplifierSelection(model: widget.model),
        },
        _RootDestination.midi => _ControllerSelection(model: widget.model),
        _RootDestination.amps => _AmplifierSelection(model: widget.model),
        _RootDestination.presets => _Mappings(model: widget.model),
      };
      return Scaffold(
        extendBody: true,
        appBar: AppBar(
          leadingWidth: 64,
          leading:
              destination == _RootDestination.rig &&
                  rigView == _RigView.overview
              ? IconButton(
                  onPressed: _selectController,
                  icon: const Icon(Icons.settings_input_component),
                  tooltip: 'Select controller',
                )
              : rigSubview || destination != _RootDestination.rig
              ? IconButton(
                  onPressed: _returnToRig,
                  icon: const Icon(Icons.arrow_back),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                )
              : null,
          title: Text(
            destination == _RootDestination.rig && rigView == _RigView.overview
                ? 'RIG HUB'
                : controllerVisible
                ? 'Rig Link'
                : context.l10n.appTitle,
          ),
          actions:
              destination == _RootDestination.rig &&
                  rigView == _RigView.overview
              ? <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      onPressed: _selectAmplifier,
                      icon: Icon(
                        widget.model.deviceStatus == ConnectionStatus.connected
                            ? Icons.bluetooth_connected
                            : Icons.bluetooth,
                        color:
                            widget.model.deviceStatus ==
                                ConnectionStatus.connected
                            ? SonicLuxe.primary
                            : SonicLuxe.onSurfaceVariant,
                      ),
                      tooltip: 'Select amplifier',
                    ),
                  ),
                ]
              : controllerVisible
              ? const <Widget>[
                  Padding(
                    padding: EdgeInsets.only(right: 20),
                    child: Icon(
                      Icons.bluetooth_searching,
                      color: SonicLuxe.primary,
                    ),
                  ),
                ]
              : amplifierVisible
              ? const <Widget>[
                  Padding(
                    padding: EdgeInsets.only(right: 20),
                    child: Icon(
                      Icons.bluetooth_connected,
                      color: SonicLuxe.primary,
                    ),
                  ),
                ]
              : null,
        ),
        body: body,
        bottomNavigationBar: SonicLuxeBottomNavigation(
          selectedIndex: destination.index,
          onDestinationSelected: _selectDestination,
          surfaceOpacity: destination == _RootDestination.rig ? 0.9 : 0.7,
          roundedTop:
              destination != _RootDestination.rig ||
              rigView != _RigView.overview,
          destinations: const <SonicLuxeNavigationDestination>[
            SonicLuxeNavigationDestination(
              label: 'Rig',
              icon: Icons.settings_input_hdmi_outlined,
              selectedIcon: Icons.settings_input_hdmi,
            ),
            SonicLuxeNavigationDestination(
              label: 'Midi',
              icon: Icons.settings_remote_outlined,
              selectedIcon: Icons.settings_remote,
            ),
            SonicLuxeNavigationDestination(
              label: 'Amps',
              icon: Icons.speaker_outlined,
              selectedIcon: Icons.speaker,
            ),
            SonicLuxeNavigationDestination(
              label: 'Presets',
              icon: Icons.equalizer_outlined,
              selectedIcon: Icons.equalizer,
            ),
          ],
        ),
      );
    },
  );
}

enum _RootDestination { rig, midi, amps, presets }

enum _RigView { overview, controllers, amplifiers }

String _dashboardControllerName(AppModel model) {
  final String name = model.selectedController?.name ?? 'M-Vave';
  return name.toLowerCase().contains('m-vave') ? 'M-Vave' : name;
}

String _dashboardAmplifierName(AppModel model) {
  final String name = model.selectedDevice?.name ?? 'Spark Go';
  return name.toLowerCase().contains('spark') ? 'Spark Go' : name;
}

final class _ControllerSelection extends StatelessWidget {
  const _ControllerSelection({required this.model});
  final AppModel model;

  @override
  Widget build(BuildContext context) {
    final List<ControllerSelectionDevice> devices = model.controllers
        .map(
          (item) => ControllerSelectionDevice(
            id: item.id,
            name: _controllerDisplayName(item.name),
            state:
                model.controllerStatus == ConnectionStatus.connected &&
                    model.selectedController?.id == item.id
                ? ControllerSelectionDeviceState.connected
                : ControllerSelectionDeviceState.available,
            icon: _controllerIcon(item.name),
          ),
        )
        .toList(growable: false);
    return ControllerSelectionScreen(
      devices: devices,
      scanning: model.scanningController,
      onScan: () => unawaited(model.scanControllers()),
      onConnect: (String id) {
        final item = model.controllers
            .where((entry) => entry.id == id)
            .firstOrNull;
        if (item != null) unawaited(model.connectController(item));
      },
      onDisconnect: (_) => unawaited(model.disconnectController()),
    );
  }

  static String _controllerDisplayName(String hardwareName) {
    final String normalized = hardwareName.toLowerCase();
    if (normalized.contains('chocolate') || normalized.contains('footctrl')) {
      return 'M-Vave Chocolate';
    }
    return hardwareName;
  }

  static ControllerSelectionIcon _controllerIcon(String hardwareName) {
    final String normalized = hardwareName.toLowerCase();
    if (normalized.contains('airstep') || normalized.contains('keyboard')) {
      return ControllerSelectionIcon.keyboard;
    }
    if (normalized.contains('fcb')) return ControllerSelectionIcon.expression;
    return ControllerSelectionIcon.pedalboard;
  }
}

final class _AmplifierSelection extends StatelessWidget {
  const _AmplifierSelection({required this.model});
  final AppModel model;

  @override
  Widget build(BuildContext context) {
    final target = model.devices.firstOrNull;
    return ListView(
      key: const ValueKey<String>('amplifiers'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: <Widget>[
        Text(
          'Connect amplifier',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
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
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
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
          child: Image.asset(
            'assets/images/sonic_luxe_amp.png',
            fit: BoxFit.cover,
          ),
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
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: SonicLuxe.primary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Compact, portable tone for practice, recording, and wherever the session takes you.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onConnect,
                icon: Icon(
                  connected
                      ? Icons.bluetooth_disabled
                      : hasTarget
                      ? Icons.bluetooth_connected
                      : Icons.radar,
                ),
                label: Text(
                  connected
                      ? 'DISCONNECT'
                      : hasTarget
                      ? 'CONNECT NOW'
                      : 'SCAN FOR AMPLIFIERS',
                ),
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
  const _NearbyAmplifier({
    required this.name,
    required this.signal,
    required this.onTap,
  });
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
  const _GearIcon({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: SonicLuxe.surfaceHigh,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: SonicLuxe.outlineVariant),
    ),
    child: Icon(icon, color: SonicLuxe.primary),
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
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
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
              color: learning ? SonicLuxe.primary : SonicLuxe.outlineVariant,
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
