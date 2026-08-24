import 'package:flutter/material.dart';
import '../../domain/connection/connection_status.dart';
import '../../domain/device/device_action.dart';
import '../app_model.dart';
import '../localization/l10n.dart';

final class RootScreen extends StatefulWidget {
  const RootScreen({required this.model, super.key});
  final AppModel model;
  @override
  State<RootScreen> createState() => _RootScreenState();
}

final class _RootScreenState extends State<RootScreen> {
  int index = 0;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.appTitle.toUpperCase(),
          style: const TextStyle(fontSize: 16, letterSpacing: 2),
        ),
      ),
      body: IndexedStack(
        index: index,
        children: <Widget>[
          _Home(model: widget.model),
          _Devices(model: widget.model),
          _Mappings(model: widget.model),
          const _Settings(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: context.l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bluetooth_outlined),
            selectedIcon: const Icon(Icons.bluetooth),
            label: context.l10n.devices,
          ),
          NavigationDestination(
            icon: const Icon(Icons.route_outlined),
            selectedIcon: const Icon(Icons.route),
            label: context.l10n.mappings,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: context.l10n.settings,
          ),
        ],
      ),
    ),
  );
}

final class _Home extends StatelessWidget {
  const _Home({required this.model});
  final AppModel model;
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
        const SizedBox(height: 28),
        _StatusCard(
          label: context.l10n.controller,
          name: model.selectedController?.name ?? 'M-VAVE Chocolate Plus',
          status: model.controllerStatus,
        ),
        const SizedBox(height: 12),
        _StatusCard(
          label: context.l10n.device,
          name: model.selectedDevice?.name ?? 'Positive Grid Spark GO',
          status: model.deviceStatus,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: ready ? const Color(0xffd7ff4f) : const Color(0xff1c201c),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                ready ? Icons.link : Icons.link_off,
                color: ready ? Colors.black : Colors.white54,
              ),
              const SizedBox(width: 12),
              Text(
                '${context.l10n.bridge.toUpperCase()}  •  ${(ready ? context.l10n.ready : context.l10n.notReady).toUpperCase()}',
                style: TextStyle(
                  color: ready ? Colors.black : Colors.white70,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.label,
    required this.name,
    required this.status,
  });
  final String label;
  final String name;
  final ConnectionStatus status;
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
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
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: TextStyle(
                      color: connected
                          ? const Color(0xffd7ff4f)
                          : Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: connected ? const Color(0xffd7ff4f) : Colors.white24,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _Devices extends StatelessWidget {
  const _Devices({required this.model});
  final AppModel model;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: <Widget>[
      Text(
        context.l10n.controller,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 12),
      FilledButton.tonalIcon(
        onPressed: model.scanningController ? null : model.scanControllers,
        icon: const Icon(Icons.search),
        label: Text(context.l10n.scanController),
      ),
      ...model.controllers.map(
        (item) => ListTile(
          title: Text(item.name),
          subtitle: Text(item.id),
          trailing: FilledButton(
            onPressed: () => model.connectController(item),
            child: Text(context.l10n.connect),
          ),
        ),
      ),
      const SizedBox(height: 32),
      Text(
        context.l10n.device,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 12),
      FilledButton.tonalIcon(
        onPressed: model.scanningDevice ? null : model.scanDevices,
        icon: const Icon(Icons.search),
        label: Text(context.l10n.scanDevice),
      ),
      ...model.devices.map(
        (item) => ListTile(
          title: Text(item.name),
          subtitle: Text(item.id),
          trailing: FilledButton(
            onPressed: () => model.connectDevice(item),
            child: Text(context.l10n.connect),
          ),
        ),
      ),
    ],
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
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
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
        return FilledButton.tonal(
          onPressed: () => model.learn(action),
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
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

final class _Settings extends StatelessWidget {
  const _Settings();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(context.l10n.about, textAlign: TextAlign.center),
    ),
  );
}
