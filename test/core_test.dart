import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_gear_bridge/application/bridge/bridge_service.dart';
import 'package:universal_gear_bridge/application/mapping/action_mapper.dart';
import 'package:universal_gear_bridge/domain/connection/connection_status.dart';
import 'package:universal_gear_bridge/domain/device/device_action.dart';
import 'package:universal_gear_bridge/domain/identity/gear_identity.dart';
import 'package:universal_gear_bridge/domain/midi/midi_event.dart';
import 'package:universal_gear_bridge/ports/controller_port.dart';
import 'package:universal_gear_bridge/ports/device_port.dart';

void main() {
  group('MIDI parsing', () {
    test('parses CC, PC, note on, note off and velocity-zero note off', () {
      expect(parseMidiBytes(<int>[0xb2, 21, 127]), isA<MidiControlChange>());
      expect(parseMidiBytes(<int>[0xc1, 3]), isA<MidiProgramChange>());
      expect(parseMidiBytes(<int>[0x90, 60, 100]), isA<MidiNoteOn>());
      expect(parseMidiBytes(<int>[0x80, 60, 20]), isA<MidiNoteOff>());
      expect(parseMidiBytes(<int>[0x90, 60, 0]), isA<MidiNoteOff>());
      expect(parseMidiBytes(<int>[0xf8]), isNull);
    });
  });
  test('mapper maps independently of hardware', () {
    final ActionMapper mapper = ActionMapper(<String, String>{
      'pc:0:2': const NextPreset().key,
    });
    expect(
      mapper.map(const MidiProgramChange(channel: 0, program: 2)),
      isA<NextPreset>(),
    );
    mapper.learn(
      const MidiNoteOn(channel: 1, note: 64, velocity: 127),
      const ToggleEffect(EffectType.reverb),
    );
    expect(
      mapper.map(const MidiNoteOn(channel: 1, note: 64, velocity: 1)),
      isA<ToggleEffect>(),
    );
    mapper.learn(
      const MidiProgramChange(channel: 0, program: 3),
      const SelectPreset(3),
    );
    final DeviceAction? preset = mapper.map(
      const MidiProgramChange(channel: 0, program: 3),
    );
    expect(preset, isA<SelectPreset>());
    expect((preset! as SelectPreset).preset, 3);
  });
  group('BridgeService', () {
    test('forwards exactly once only when both ports are connected', () async {
      final FakeController controller = FakeController(
        ConnectionStatus.connected,
      );
      final FakeDevice device = FakeDevice(ConnectionStatus.connected);
      final BridgeService bridge = BridgeService(
        controller,
        device,
        ActionMapper(<String, String>{'cc:0:21': const NextPreset().key}),
      )..start();
      controller.emit(
        const MidiControlChange(channel: 0, controller: 21, value: 127),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(device.actions, hasLength(1));
      expect(device.actions.single, isA<NextPreset>());
      await bridge.dispose();
    });
    test(
      'drops events and remains not ready while device disconnected',
      () async {
        final FakeController controller = FakeController(
          ConnectionStatus.connected,
        );
        final FakeDevice device = FakeDevice(ConnectionStatus.disconnected);
        final BridgeService bridge = BridgeService(
          controller,
          device,
          ActionMapper(<String, String>{'cc:0:21': const NextPreset().key}),
        )..start();
        controller.emit(
          const MidiControlChange(channel: 0, controller: 21, value: 127),
        );
        await Future<void>.delayed(Duration.zero);
        expect(device.actions, isEmpty);
        expect(bridge.status, BridgeStatus.notReady);
        await bridge.dispose();
      },
    );
    test('serializes commands in arrival order', () async {
      final FakeController controller = FakeController(
        ConnectionStatus.connected,
      );
      final FakeDevice device = FakeDevice(
        ConnectionStatus.connected,
        delay: const Duration(milliseconds: 5),
      );
      final BridgeService bridge = BridgeService(
        controller,
        device,
        ActionMapper(<String, String>{
          'cc:0:20': const PreviousPreset().key,
          'cc:0:21': const NextPreset().key,
        }),
      )..start();
      controller.emit(
        const MidiControlChange(channel: 0, controller: 20, value: 127),
      );
      controller.emit(
        const MidiControlChange(channel: 0, controller: 21, value: 127),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(device.actions[0], isA<PreviousPreset>());
      expect(device.actions[1], isA<NextPreset>());
      await bridge.dispose();
    });
    test('publishes a learn result and updates the mapping', () async {
      final FakeController controller = FakeController(
        ConnectionStatus.connected,
      );
      final FakeDevice device = FakeDevice(ConnectionStatus.disconnected);
      final ActionMapper mapper = ActionMapper(<String, String>{});
      final BridgeService bridge = BridgeService(controller, device, mapper)
        ..start()
        ..beginLearning(const NextPreset());
      final Future<MidiLearnResult> learned = bridge.learnResults.first;
      controller.emit(
        const MidiControlChange(channel: 0, controller: 42, value: 127),
      );
      expect((await learned).event.signature, 'cc:0:42');
      expect(
        mapper.map(
          const MidiControlChange(channel: 0, controller: 42, value: 1),
        ),
        isA<NextPreset>(),
      );
      expect(bridge.learningAction, isNull);
      await bridge.dispose();
    });
  });
}

final class FakeController implements ControllerPort {
  FakeController(this._state);
  ConnectionStatus _state;
  final StreamController<MidiEvent> events =
      StreamController<MidiEvent>.broadcast();
  void emit(MidiEvent event) => events.add(event);
  @override
  ConnectionStatus get connectionState => _state;
  @override
  Stream<MidiEvent> get midiEvents => events.stream;
  @override
  Stream<ConnectionStatus> get states => const Stream<ConnectionStatus>.empty();
  @override
  Future<void> connect(ControllerIdentity identity) async {
    _state = ConnectionStatus.connected;
  }

  @override
  Future<void> disconnect() async {
    _state = ConnectionStatus.disconnected;
  }

  @override
  Future<List<ControllerIdentity>> scan() async => <ControllerIdentity>[];
}

final class FakeDevice implements DevicePort {
  FakeDevice(this._state, {this.delay = Duration.zero});
  ConnectionStatus _state;
  final Duration delay;
  final List<DeviceAction> actions = <DeviceAction>[];
  @override
  ConnectionStatus get connectionState => _state;
  @override
  Stream<ConnectionStatus> get states => const Stream<ConnectionStatus>.empty();
  @override
  Future<void> connect(DeviceIdentity identity) async {
    _state = ConnectionStatus.connected;
  }

  @override
  Future<void> disconnect() async {
    _state = ConnectionStatus.disconnected;
  }

  @override
  Future<void> execute(DeviceAction action) async {
    await Future<void>.delayed(delay);
    actions.add(action);
  }

  @override
  Future<List<DeviceIdentity>> scan() async => <DeviceIdentity>[];
}
