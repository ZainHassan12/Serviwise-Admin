// lib/utils/logger.dart
class Logger {
  static const _reset = '\x1B[0m';
  static const _blue = '\x1B[34m';
  static const _green = '\x1B[32m';
  static const _red = '\x1B[31m';

  static void _log(String label, String color, String message) {
    final timestamp = DateTime.now().toIso8601String();
    print('$color[$timestamp] [$label] $message$_reset');
  }

  static void info(String message) => _log('INFO', _blue, message);
  static void success(String message) => _log('SUCCESS', _green, message);
  static void error(String message) => _log('ERROR', _red, message);
}
