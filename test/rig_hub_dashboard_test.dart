import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_gear_bridge/presentation/screens/rig_hub_dashboard.dart';
import 'package:universal_gear_bridge/presentation/theme/app_theme.dart';
import 'package:universal_gear_bridge/presentation/widgets/sonic_luxe_bottom_navigation.dart';

void main() {
  setUpAll(() async {
    final FontLoader montserrat = FontLoader('Montserrat')
      ..addFont(rootBundle.load('assets/fonts/Montserrat-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Montserrat-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Montserrat-Bold.ttf'));
    final FontLoader inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    final FontLoader materialIcons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait(<Future<void>>[
      montserrat.load(),
      inter.load(),
      materialIcons.load(),
    ]);
  });

  testWidgets('matches the Stitch dashboard hierarchy at 390x1072', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1072);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_referenceApp());
    await tester.pump();

    expect(find.text('RIG HUB'), findsOneWidget);
    expect(find.text('CURRENT PRESET'), findsOneWidget);
    expect(find.text('SOLO BOOST'), findsOneWidget);
    expect(find.text('Preset Library'), findsOneWidget);
    expect(find.text('Signal Chain'), findsOneWidget);
    expect(find.text('M-Vave'), findsOneWidget);
    expect(find.text('Spark Go'), findsOneWidget);
    expect(find.text('Footswitch Mapping'), findsOneWidget);
    expect(find.text('DRIVE'), findsOneWidget);
    expect(find.text('MOD'), findsOneWidget);
    expect(find.text('DELAY'), findsOneWidget);
    expect(find.text('REVERB'), findsOneWidget);
    expect(find.text('MIDI Active'), findsOneWidget);
    expect(find.text('Amp Connected'), findsOneWidget);

    final Rect hero = tester.getRect(
      find.byKey(const ValueKey<String>('current-preset-panel')),
    );
    expect(hero.left, 20);
    expect(hero.top, 80);
    expect(hero.width, 350);
    expect(hero.height, 192);

    final Rect signal = tester.getRect(
      find.byKey(const ValueKey<String>('signal-chain-panel')),
    );
    expect(signal.top, hero.bottom + 24);
    expect(signal.width, 350);

    final Rect mapping = tester.getRect(
      find.byKey(const ValueKey<String>('footswitch-mapping-panel')),
    );
    expect(tester.getRect(find.byType(GridView)).height, 232);
    expect(mapping.height, 332);

  });

  testWidgets('routes all dashboard actions and renders disconnected states', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1072);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final List<String> actions = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: RigHubDashboard(
            currentPreset: 'Solo Boost',
            controllerName: 'M-Vave',
            amplifierName: 'Spark Go',
            footswitches: _footswitches,
            midiConnected: false,
            amplifierConnected: false,
            onOpenPresetLibrary: () => actions.add('presets'),
            onOpenController: () => actions.add('controller'),
            onOpenAmplifier: () => actions.add('amplifier'),
            onEditFootswitches: () => actions.add('edit'),
          ),
        ),
      ),
    );

    expect(find.text('MIDI Inactive'), findsOneWidget);
    expect(find.text('Amp Disconnected'), findsOneWidget);

    await tester.tap(find.text('Preset Library'));
    await tester.tap(find.text('M-Vave'));
    await tester.tap(find.text('Spark Go'));
    await tester.tap(find.byTooltip('Edit footswitch mapping'));
    expect(actions, <String>['presets', 'controller', 'amplifier', 'edit']);
  });
}

const List<RigHubFootswitch> _footswitches = <RigHubFootswitch>[
  RigHubFootswitch(switchLabel: 'A', actionLabel: 'Drive', active: true),
  RigHubFootswitch(switchLabel: 'B', actionLabel: 'Mod'),
  RigHubFootswitch(switchLabel: 'C', actionLabel: 'Delay'),
  RigHubFootswitch(switchLabel: 'D', actionLabel: 'Reverb'),
];

Widget _referenceApp() => MaterialApp(
  theme: AppTheme.dark(),
  home: Scaffold(
    extendBody: true,
    appBar: AppBar(
      leadingWidth: 64,
      leading: const Icon(Icons.settings_input_component),
      title: const Text('RIG HUB'),
      actions: const <Widget>[
        Padding(
          padding: EdgeInsets.only(right: 20),
          child: Icon(Icons.bluetooth_connected, color: SonicLuxe.primary),
        ),
      ],
    ),
    body: RigHubDashboard(
      currentPreset: 'Solo Boost',
      controllerName: 'M-Vave',
      amplifierName: 'Spark Go',
      footswitches: _footswitches,
      midiConnected: true,
      amplifierConnected: true,
      onOpenPresetLibrary: _noop,
      onOpenController: _noop,
      onOpenAmplifier: _noop,
      onEditFootswitches: _noop,
    ),
    bottomNavigationBar: SonicLuxeBottomNavigation(
      selectedIndex: 0,
      onDestinationSelected: _noopIndex,
      surfaceOpacity: 0.9,
      roundedTop: false,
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
  ),
);

void _noop() {}
void _noopIndex(int _) {}
