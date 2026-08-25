import 'dart:async';
import '../../domain/connection/connection_status.dart';
import '../../domain/identity/gear_identity.dart';
import '../../ports/controller_port.dart';
import '../../ports/device_port.dart';
import '../../ports/identity_store.dart';

final class ConnectionOrchestrator {
  ConnectionOrchestrator(this.controller, this.device, this.store);
  final ControllerPort controller;
  final DevicePort device;
  final IdentityStore store;
  Timer? _controllerRetry;
  Timer? _deviceRetry;

  Future<void> restore() async {
    final (ControllerIdentity? savedController, DeviceIdentity? savedDevice) =
        await (store.loadController(), store.loadDevice()).wait;
    if (savedController != null) {
      unawaited(_reconnectController(savedController));
    }
    if (savedDevice != null) {
      unawaited(_reconnectDevice(savedDevice));
    }
  }

  Future<void> connectController(ControllerIdentity identity) async {
    _controllerRetry?.cancel();
    if (controller.connectionState == ConnectionStatus.connected) {
      await controller.disconnect();
    }
    await controller.connect(identity);
    if (controller.connectionState == ConnectionStatus.connected) {
      await store.saveController(identity);
    }
  }

  Future<void> connectDevice(DeviceIdentity identity) async {
    _deviceRetry?.cancel();
    if (device.connectionState == ConnectionStatus.connected) {
      await device.disconnect();
    }
    await device.connect(identity);
    if (device.connectionState == ConnectionStatus.connected) {
      await store.saveDevice(identity);
    }
  }

  Future<void> disconnectController() async {
    _controllerRetry?.cancel();
    await controller.disconnect();
    await store.clearController();
  }

  Future<void> disconnectDevice() async {
    _deviceRetry?.cancel();
    await device.disconnect();
    await store.clearDevice();
  }

  Future<void> _reconnectController(ControllerIdentity saved) async {
    final List<ControllerIdentity> found = await controller.scan();
    final ControllerIdentity? match = found
        .where((e) => e.id == saved.id)
        .firstOrNull;
    if (match != null) await controller.connect(match);
    if (controller.connectionState != ConnectionStatus.connected) {
      _controllerRetry = Timer(
        const Duration(seconds: 4),
        () => _reconnectController(saved),
      );
    }
  }

  Future<void> _reconnectDevice(DeviceIdentity saved) async {
    final List<DeviceIdentity> found = await device.scan();
    final DeviceIdentity? match = found
        .where((e) => e.id == saved.id)
        .firstOrNull;
    if (match != null) await device.connect(match);
    if (device.connectionState != ConnectionStatus.connected) {
      _deviceRetry = Timer(
        const Duration(seconds: 4),
        () => _reconnectDevice(saved),
      );
    }
  }

  void dispose() {
    _controllerRetry?.cancel();
    _deviceRetry?.cancel();
  }
}
