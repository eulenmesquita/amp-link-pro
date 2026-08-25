import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_gear_bridge/presentation/screens/controller_selection_screen.dart';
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

  const List<ControllerSelectionDevice> referenceDevices =
      <ControllerSelectionDevice>[
        ControllerSelectionDevice(
          id: 'mvave',
          name: 'M-Vave Chocolate',
          state: ControllerSelectionDeviceState.available,
          icon: ControllerSelectionIcon.pedalboard,
        ),
        ControllerSelectionDevice(
          id: 'airstep',
          name: 'Airstep Play',
          state: ControllerSelectionDeviceState.available,
          icon: ControllerSelectionIcon.keyboard,
        ),
        ControllerSelectionDevice(
          id: 'fcb1010',
          name: 'FCB1010 BT',
          state: ControllerSelectionDeviceState.outOfRange,
          icon: ControllerSelectionIcon.expression,
        ),
      ];

  testWidgets('matches the Stitch reference hierarchy at 390x916', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 916);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          extendBody: true,
          appBar: AppBar(
            leading: const Icon(Icons.arrow_back),
            title: const Text('Rig Link'),
            actions: const <Widget>[
              Padding(
                padding: EdgeInsets.only(right: 20),
                child: Icon(Icons.bluetooth_searching),
              ),
            ],
          ),
          body: ControllerSelectionScreen(
            devices: referenceDevices,
            scanning: true,
            onScan: () {},
            onConnect: (_) {},
            onDisconnect: (_) {},
          ),
          bottomNavigationBar: SonicLuxeBottomNavigation(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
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
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Connect Controller'), findsOneWidget);
    expect(find.text('SCANNING FOR DEVICES...'), findsOneWidget);
    expect(find.text('M-Vave Chocolate'), findsOneWidget);
    expect(find.text('Airstep Play'), findsOneWidget);
    expect(find.text('FCB1010 BT'), findsOneWidget);
    expect(find.text('Available to connect'), findsNWidgets(2));
    expect(find.text('Out of range'), findsOneWidget);
    expect(find.text("Can't find your controller?"), findsNothing);

    final Rect firstCard = tester.getRect(
      find.byKey(const ValueKey<String>('controller-card-mvave')),
    );
    expect(firstCard.left, 20);
    expect(firstCard.width, 350);
  });

  testWidgets('routes enabled actions and keeps out-of-range disabled', (
    WidgetTester tester,
  ) async {
    String? connectedId;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: ControllerSelectionScreen(
            devices: referenceDevices,
            scanning: false,
            onScan: () {},
            onConnect: (String id) => connectedId = id,
            onDisconnect: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Connect').first);
    expect(connectedId, 'mvave');

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('controller-card-fcb1010')),
      200,
    );
    final Finder disabledCard = find.byKey(
      const ValueKey<String>('controller-card-fcb1010'),
    );
    expect(
      find.descendant(of: disabledCard, matching: find.text('Connect')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: disabledCard, matching: find.text('Connect')),
    );
    expect(connectedId, 'mvave');
  });
}
