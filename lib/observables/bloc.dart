part of 'observable.dart';

class RainCubit extends Cubit<double> {
  RainCubit() : super(0.0);

  void updatePosition(double position) {
    emit(position);
  }
}

class BlocObservable implements Observable {
  @override
  ObservableType get type => ObservableType.bloc;

  var _cubit = RainCubit();

  RainCubit get cubit => _cubit;

  @override
  double get value => _cubit.state;

  @override
  set value(double value) => _cubit.updatePosition(value);

  @override
  VoidCallback subscribe(void Function(double p1) callback) {
    final subscription = _cubit.stream.listen(callback);
    return subscription.cancel;
  }

  @override
  void dispose() {
    _cubit.close();
    _cubit = RainCubit();
  }
}

