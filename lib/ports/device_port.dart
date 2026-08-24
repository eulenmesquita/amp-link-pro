import '../domain/connection/connection_status.dart';
import '../domain/device/device_action.dart';
import '../domain/identity/gear_identity.dart';

abstract interface class DevicePort {
  Stream<ConnectionStatus> get states;
  ConnectionStatus get connectionState;
  Future<List<DeviceIdentity>> scan();
  Future<void> connect(DeviceIdentity identity);
  Future<void> disconnect();
  Future<void> execute(DeviceAction action);
}
