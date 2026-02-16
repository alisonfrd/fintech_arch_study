import 'package:flutter/material.dart';

import '../result/result.dart';

abstract class Command<T> extends ChangeNotifier {
  bool _running = false;
  bool get running => _running;

  Result<T>? _result;
  Result<T>? get result => _result;

  bool get completed => _result is Ok<T>;
  bool get error => _result is Err<T>;

  Exception? get exception => switch (_result) {
    Err<T>(:final error) => error,
    _ => null,
  };

  void clear() {
    _running = false;
    _result = null;
    notifyListeners();
  }

  Future<void> _execute(Future<Result<T>> Function() action) async {
    if (_running) return;
    _running = true;
    _result = null;
    notifyListeners();

    try {
      _result = await action();
    } finally {
      _running = false;
      notifyListeners();
    }
  }
}

final class Command0<T> extends Command<T> {
  Command0(this._action);
  final Future<Result<T>> Function() _action;

  Future<void> execute() => _execute(_action);
}

final class Command1<A, T> extends Command<T> {
  Command1(this._action);
  final Future<Result<T>> Function(A arg) _action;

  Future<void> execute(A arg) => _execute(() => _action(arg));
}
