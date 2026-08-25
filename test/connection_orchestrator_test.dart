import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_gear_bridge/application/connection/connection_orchestrator.dart';
import 'package:universal_gear_bridge/domain/connection/connection_status.dart';
import 'package:universal_gear_bridge/domain/device/device_action.dart';
import 'package:universal_gear_bridge/domain/identity/gear_identity.dart';
import 'package:universal_gear_bridge/domain/midi/midi_event.dart';
import 'package:universal_gear_bridge/ports/controller_port.dart';
import 'package:universal_gear_bridge/ports/device_port.dart';
import 'package:universal_gear_bridge/ports/identity_store.dart';

void main() {
  test(
    'restore ignores lookalikes and connects only saved identities',
    () async {
      const ControllerIdentity controllerA = ControllerIdentity(
        id: 'controller-a',
        name: 'Chocolate Plus',
      );
      const DeviceIdentity deviceA = DeviceIdentity(
        id: 'spark-a',
        name: 'Spark GO',
      );
      final ScanningController controller = ScanningController(
        <ControllerIdentity>[
          const ControllerIdentity(id: 'controller-b', name: 'Chocolate Plus'),
          controllerA,
        ],
      );
      final ScanningDevice device = ScanningDevice(<DeviceIdentity>[
        const DeviceIdentity(id: 'spark-b', name: 'Spark GO'),
        deviceA,
      ]);
      final ConnectionOrchestrator orchestrator = ConnectionOrchestrator(
        controller,
        device,
        MemoryStore(controllerA, deviceA),
      );
      await orchestrator.restore();
      await Future<void>.delayed(Duration.zero);
      expect(controller.connectedId, controllerA.id);
      expect(device.connectedId, deviceA.id);
      orchestrator.dispose();
    },
  );
}

final class MemoryStore implements IdentityStore {
  MemoryStore(this.controller, this.device);
  final ControllerIdentity? controller;
  final DeviceIdentity? device;
  @override
  Future<ControllerIdentity?> loadController() async => controller;
  @override
  Future<DeviceIdentity?> loadDevice() async => device;
  @override
  Future<void> saveController(ControllerIdentity identity) async {}
  @override
  Future<void> saveDevice(DeviceIdentity identity) async {}
  @override
  Future<void> clearController() async {}
  @override
  Future<void> clearDevice() async {}
}

final class ScanningController implements ControllerPort {
  ScanningController(this.found);
  final List<ControllerIdentity> found;
  String? connectedId;
  ConnectionStatus state = ConnectionStatus.disconnected;
  @override
  ConnectionStatus get connectionState => state;
  @override
  Stream<MidiEvent> get midiEvents => const Stream<MidiEvent>.empty();
  @override
  Stream<ConnectionStatus> get states => const Stream<ConnectionStatus>.empty();
  @override
  Future<List<ControllerIdentity>> scan() async => found;
  @override
  Future<void> connect(ControllerIdentity identity) async {
    connectedId = identity.id;
    state = ConnectionStatus.connected;
  }

  @override
  Future<void> disconnect() async {
    state = ConnectionStatus.disconnected;
  }
}

final class ScanningDevice implements DevicePort {
  ScanningDevice(this.found);
  final List<DeviceIdentity> found;
  String? connectedId;
  ConnectionStatus state = ConnectionStatus.disconnected;
  @override
  ConnectionStatus get connectionState => state;
  @override
  Stream<ConnectionStatus> get states => const Stream<ConnectionStatus>.empty();
  @override
  Future<List<DeviceIdentity>> scan() async => found;
  @override
  Future<void> connect(DeviceIdentity identity) async {
    connectedId = identity.id;
    state = ConnectionStatus.connected;
  }

  @override
  Future<void> disconnect() async {
    state = ConnectionStatus.disconnected;
  }

  @override
  Future<void> execute(DeviceAction action) async {}
}
