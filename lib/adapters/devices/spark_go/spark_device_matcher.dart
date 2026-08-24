final class SparkDeviceMatcher {
  static const String serviceUuid = '0000ffc0-0000-1000-8000-00805f9b34fb';
  static const String writeUuid = '0000ffc1-0000-1000-8000-00805f9b34fb';
  static const String notifyUuid = '0000ffc2-0000-1000-8000-00805f9b34fb';
  bool matches({required String name, required Iterable<String> serviceUuids}) {
    final String normalizedName = name.trim().toLowerCase();
    if (normalizedName.contains('audio')) {
      return false;
    }
    return serviceUuids.any(
          (String uuid) => uuid.toLowerCase() == serviceUuid,
        ) ||
        normalizedName == 'spark go' ||
        normalizedName.contains('spark go ble');
  }
}
