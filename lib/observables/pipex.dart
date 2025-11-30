part of 'observable.dart';

class PipeXObservable implements Observable {
  @override
  ObservableType get type => ObservableType.pipex;

  var _pipe = px.Pipe<double>(0.0,autoDispose: true);

  px.Pipe<double> get pipe => _pipe;

  @override
  set value(double value) {
    _pipe.value = value;
  }

  @override
  double get value => _pipe.value;

  @override
  VoidCallback subscribe(void Function(double) callback) {
    _pipe.addListener(callback);

    return () {
      _pipe.removeListener(callback);
    };
  }

  @override
  void dispose() {
    _pipe.dispose();
    _pipe = px.Pipe<double>(0.0);
  }
}
