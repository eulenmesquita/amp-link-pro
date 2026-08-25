import 'dart:async';

import 'package:flutter/foundation.dart';

import '../application/bridge/bridge_service.dart';
import '../composition/dependencies.dart';
import '../domain/connection/connection_status.dart';
import '../domain/device/device_action.dart';
import '../domain/identity/gear_identity.dart';

final class AppModel extends ChangeNotifier {
  AppModel(this.dependencies) {
    _subscriptions.add(
      dependencies.controller.states.listen((_) => notifyListeners()),
    );
    _subscriptions.add(
      dependencies.device.states.listen((_) => notifyListeners()),
    );
    _learnSubscription = dependencies.bridge.learnResults.listen(
      _onMidiLearned,
    );
    unawaited(_restore());
  }
  final Dependencies dependencies;
  final List<StreamSubscription<ConnectionStatus>> _subscriptions =
      <StreamSubscription<ConnectionStatus>>[];
  StreamSubscription<MidiLearnResult>? _learnSubscription;
  List<ControllerIdentity> controllers = <ControllerIdentity>[];
  List<DeviceIdentity> devices = <DeviceIdentity>[];
  ControllerIdentity? selectedController;
  DeviceIdentity? selectedDevice;
  bool scanningController = false;
  bool scanningDevice = false;
  ConnectionStatus get controllerStatus =>
      dependencies.controller.connectionState;
  ConnectionStatus get deviceStatus => dependencies.device.connectionState;
  BridgeStatus get bridgeStatus => dependencies.bridge.status;
  Future<void> _restore() async {
    selectedController = await dependencies.store.loadController();
    selectedDevice = await dependencies.store.loadDevice();
    notifyListeners();
    await dependencies.connections.restore();
  }

  Future<void> scanControllers() async {
    scanningController = true;
    notifyListeners();
    try {
      controllers = await dependencies.controller.scan();
    } finally {
      scanningController = false;
      notifyListeners();
    }
  }

  Future<void> scanDevices() async {
    scanningDevice = true;
    notifyListeners();
    try {
      devices = await dependencies.device.scan();
    } finally {
      scanningDevice = false;
      notifyListeners();
    }
  }

  Future<void> connectController(ControllerIdentity identity) async {
    await dependencies.connections.connectController(identity);
    if (controllerStatus == ConnectionStatus.connected) {
      selectedController = identity;
    }
    notifyListeners();
  }

  Future<void> connectDevice(DeviceIdentity identity) async {
    await dependencies.connections.connectDevice(identity);
    if (deviceStatus == ConnectionStatus.connected) {
      selectedDevice = identity;
    }
    notifyListeners();
  }

  Future<void> disconnectController() async {
    await dependencies.connections.disconnectController();
    selectedController = null;
    notifyListeners();
  }

  Future<void> disconnectDevice() async {
    await dependencies.connections.disconnectDevice();
    selectedDevice = null;
    notifyListeners();
  }

  void learn(DeviceAction action) {
    dependencies.bridge.beginLearning(action);
    notifyListeners();
  }

  Future<void> saveMappings() =>
      dependencies.store.saveMappings(dependencies.mapper.mappings);

  void _onMidiLearned(MidiLearnResult result) {
    unawaited(saveMappings());
    notifyListeners();
  }

  @override
  void dispose() {
    for (final StreamSubscription<ConnectionStatus> subscription
        in _subscriptions) {
      subscription.cancel();
    }
    _learnSubscription?.cancel();
    dependencies.connections.dispose();
    dependencies.bridge.dispose();
    super.dispose();
  }
}
