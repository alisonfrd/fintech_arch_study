import 'dart:developer' as dev;

class AppLogger {
  const AppLogger();

  void i(String message, {Map<String, Object?>? meta}) {
    dev.log(message, name: 'INFO', error: meta);
  }

  void w(String message, {Map<String, Object?>? meta}) {
    dev.log(message, name: "WARN", error: meta);
  }

  void e(
    String message,
    Object error,
    StackTrace stack, {
    Map<String, Object?>? meta,
  }) {
    dev.log(
      message,
      name: "ERROR",
      stackTrace: stack,
      error: {"error": error, "meta": meta},
    );
  }
}
