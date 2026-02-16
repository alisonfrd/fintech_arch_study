import 'package:firebase_performance/firebase_performance.dart';

class PerfService {
  PerfService(this._perf);

  final FirebasePerformance _perf;

  Future<T> trace<T>(String name, Future<T> Function() block) async {
    final trace = _perf.newTrace(name);
    await trace.start();

    try {
      return await block();
    } finally {
      await trace.stop();
    }
  }
}
