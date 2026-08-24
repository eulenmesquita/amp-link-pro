final class ChocolateDeviceMatcher {
  bool matches(String name) {
    final String normalized = name.toLowerCase();
    return normalized.contains('footctrlplus') ||
        normalized.contains('chocolate plus') ||
        normalized.contains('m-vave');
  }
}
