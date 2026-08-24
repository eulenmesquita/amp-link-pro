import 'dart:developer' as developer;

enum LogCategory { connection, controller, midi, bridge, spark }

final class AppLogger {
  const AppLogger();
  void info(LogCategory category, String message) =>
      developer.log(message, name: category.name.toUpperCase());
  void error(LogCategory category, String message, Object error) =>
      developer.log(message, name: category.name.toUpperCase(), error: error);
}
