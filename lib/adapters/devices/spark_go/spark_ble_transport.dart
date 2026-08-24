abstract interface class SparkBleTransport {
  Future<void> write(List<int> bytes);
}
