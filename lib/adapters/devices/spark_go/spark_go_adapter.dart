import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../domain/connection/connection_status.dart';
import '../../../domain/device/device_action.dart';
import '../../../domain/identity/gear_identity.dart';
import '../../../ports/device_port.dart';
import 'spark_device_matcher.dart';
import 'spark_protocol.dart';

final class SparkGoAdapter implements DevicePort {
  SparkGoAdapter({SparkProtocol? protocol})
    : protocol = protocol ?? SparkProtocol();
  final SparkProtocol protocol;
  final SparkDeviceMatcher _matcher = SparkDeviceMatcher();
  final StreamController<ConnectionStatus> _states =
      StreamController<ConnectionStatus>.broadcast();
  ConnectionStatus _state = ConnectionStatus.idle;
  BluetoothDevice? _device;
  BluetoothCharacteristic? _write;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  StreamSubscription<List<int>>? _notificationSubscription;
  final List<int> _receivedBytes = <int>[];
  final Map<int, List<List<int>?>> _presetChunks = <int, List<List<int>?>>{};
  void _setState(ConnectionStatus value) {
    _state = value;
    _states.add(value);
  }

  @override
  ConnectionStatus get connectionState => _state;
  @override
  Stream<ConnectionStatus> get states => _states.stream;

  @override
  Future<List<DeviceIdentity>> scan() async {
    final ConnectionStatus previousState = _state;
    _setState(ConnectionStatus.scanning);
    final Map<String, DeviceIdentity> found = <String, DeviceIdentity>{};
    final StreamSubscription<List<ScanResult>> subscription = FlutterBluePlus
        .scanResults
        .listen((results) {
          for (final ScanResult result in results) {
            final String name = result.advertisementData.advName.isNotEmpty
                ? result.advertisementData.advName
                : result.device.platformName;
            if (_matcher.matches(
              name: name,
              serviceUuids: result.advertisementData.serviceUuids.map(
                (e) => e.str128,
              ),
            )) {
              found[result.device.remoteId.str] = DeviceIdentity(
                id: result.device.remoteId.str,
                name: name,
              );
            }
          }
        });
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
    await FlutterBluePlus.isScanning.where((bool value) => !value).first;
    await subscription.cancel();
    _setState(previousState == ConnectionStatus.connected
        ? ConnectionStatus.connected
        : ConnectionStatus.disconnected);
    return found.values.toList();
  }

  @override
  Future<void> connect(DeviceIdentity identity) async {
    _setState(ConnectionStatus.connecting);
    if (identity.name.toLowerCase().contains('audio')) {
      _setState(ConnectionStatus.error);
      return;
    }
    final BluetoothDevice device = BluetoothDevice.fromId(identity.id);
    await device.connect(
      timeout: const Duration(seconds: 12),
      autoConnect: false,
    );
    _setState(ConnectionStatus.discoveringServices);
    final List<BluetoothService> services = await device.discoverServices();
    final Guid sparkServiceUuid = Guid(SparkDeviceMatcher.serviceUuid);
    final Guid sparkWriteUuid = Guid(SparkDeviceMatcher.writeUuid);
    final Guid sparkNotifyUuid = Guid(SparkDeviceMatcher.notifyUuid);
    final BluetoothService? sparkService = services
        .where((BluetoothService service) => service.uuid == sparkServiceUuid)
        .firstOrNull;
    final BluetoothCharacteristic? write = sparkService?.characteristics
        .where((c) => c.uuid == sparkWriteUuid)
        .firstOrNull;
    final BluetoothCharacteristic? notify = sparkService?.characteristics
        .where((c) => c.uuid == sparkNotifyUuid)
        .firstOrNull;
    if (write == null || notify == null) {
      await device.disconnect();
      _setState(ConnectionStatus.error);
      return;
    }
    _device = device;
    _write = write;
    _connectionSubscription = device.connectionState.listen((
      BluetoothConnectionState value,
    ) {
      if (value == BluetoothConnectionState.disconnected) {
        _setState(ConnectionStatus.disconnected);
      }
    });
    _notificationSubscription = notify.onValueReceived.listen(_receiveBytes);
    await notify.setNotifyValue(true);
    await write.write(
      protocol.requestCurrentPreset(),
      withoutResponse: !write.properties.write,
    );
    _setState(ConnectionStatus.connected);
  }

  void _receiveBytes(List<int> bytes) {
    _receivedBytes.addAll(bytes);
    while (_receivedBytes.isNotEmpty) {
      final int start = _receivedBytes.indexOf(0xf0);
      if (start < 0) {
        _receivedBytes.clear();
        return;
      }
      if (start > 0) {
        _receivedBytes.removeRange(0, start);
      }
      final int end = _receivedBytes.indexOf(0xf7);
      if (end < 0) {
        return;
      }
      final SparkDecodedMessage? message = protocol.decodeChunk(
        _receivedBytes.sublist(0, end + 1),
      );
      _receivedBytes.removeRange(0, end + 1);
      if (message != null) {
        _processMessage(message);
      }
    }
  }

  void _processMessage(SparkDecodedMessage message) {
    protocol.applyHardwarePresetChange(message);
    if (message.command != 0x03 || message.subcommand != 0x01) {
      return;
    }
    final List<int> data = message.data;
    if (data.length >= 3 && data[0] > 1 && data[1] < data[0]) {
      final int count = data[0];
      final int index = data[1];
      final List<List<int>?> parts = _presetChunks.putIfAbsent(
        message.sequence,
        () => List<List<int>?>.filled(count, null),
      );
      parts[index] = data.sublist(3);
      if (parts.every((List<int>? part) => part != null)) {
        _presetChunks.remove(message.sequence);
        protocol.parsePreset(parts.expand((part) => part!).toList());
      }
      return;
    }
    protocol.parsePreset(data);
  }

  @override
  Future<void> execute(DeviceAction action) async {
    final BluetoothCharacteristic? write = _write;
    if (_state != ConnectionStatus.connected || write == null) return;
    await write.write(
      protocol.encode(action),
      withoutResponse: !write.properties.write,
    );
    if (action is SelectPreset ||
        action is NextPreset ||
        action is PreviousPreset) {
      await Future<void>.delayed(const Duration(milliseconds: 280));
      await write.write(
        protocol.requestCurrentPreset(),
        withoutResponse: !write.properties.write,
      );
    }
  }

  @override
  Future<void> disconnect() async {
    await _connectionSubscription?.cancel();
    await _notificationSubscription?.cancel();
    _connectionSubscription = null;
    _notificationSubscription = null;
    final BluetoothDevice? device = _device;
    _device = null;
    _write = null;
    _receivedBytes.clear();
    _presetChunks.clear();
    await device?.disconnect();
    _setState(ConnectionStatus.disconnected);
  }

  Future<void> dispose() async {
    await _connectionSubscription?.cancel();
    await _notificationSubscription?.cancel();
    await _states.close();
  }
}
