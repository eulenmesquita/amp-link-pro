import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/identity/gear_identity.dart';
import '../../ports/identity_store.dart';

final class LocalStore implements IdentityStore, MappingStore {
  static const String _controllerKey = 'selected_controller';
  static const String _deviceKey = 'selected_device';
  static const String _mappingsKey = 'mappings';
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();
  @override
  Future<ControllerIdentity?> loadController() async {
    final String? value = (await _prefs).getString(_controllerKey);
    return value == null
        ? null
        : ControllerIdentity.fromJson(
            jsonDecode(value) as Map<String, Object?>,
          );
  }

  @override
  Future<DeviceIdentity?> loadDevice() async {
    final String? value = (await _prefs).getString(_deviceKey);
    return value == null
        ? null
        : DeviceIdentity.fromJson(jsonDecode(value) as Map<String, Object?>);
  }

  @override
  Future<void> saveController(ControllerIdentity identity) async =>
      (await _prefs).setString(_controllerKey, jsonEncode(identity.toJson()));
  @override
  Future<void> saveDevice(DeviceIdentity identity) async =>
      (await _prefs).setString(_deviceKey, jsonEncode(identity.toJson()));
  @override
  Future<void> clearController() async =>
      (await _prefs).remove(_controllerKey);
  @override
  Future<void> clearDevice() async => (await _prefs).remove(_deviceKey);
  @override
  Future<Map<String, String>> loadMappings() async {
    final String? value = (await _prefs).getString(_mappingsKey);
    if (value == null) return <String, String>{};
    return (jsonDecode(value) as Map<String, Object?>).map(
      (String key, Object? value) => MapEntry(key, value! as String),
    );
  }

  @override
  Future<void> saveMappings(Map<String, String> mappings) async =>
      (await _prefs).setString(_mappingsKey, jsonEncode(mappings));
}
