import '../domain/identity/gear_identity.dart';

abstract interface class IdentityStore {
  Future<ControllerIdentity?> loadController();
  Future<DeviceIdentity?> loadDevice();
  Future<void> saveController(ControllerIdentity identity);
  Future<void> saveDevice(DeviceIdentity identity);
  Future<void> clearController();
  Future<void> clearDevice();
}

abstract interface class MappingStore {
  Future<Map<String, String>> loadMappings();
  Future<void> saveMappings(Map<String, String> mappings);
}
