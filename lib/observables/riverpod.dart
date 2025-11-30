part of 'observable.dart';

// Global provider container that will be shared between Observable and UI
ProviderContainer? _globalRiverpodContainer;

ProviderContainer getGlobalRiverpodContainer() {
  _globalRiverpodContainer ??= ProviderContainer();
  return _globalRiverpodContainer!;
}

final riverpodProvider = StateNotifierProvider<RainPositionNotifier, double>(
  (ref) => RainPositionNotifier(),
);

class RainPositionNotifier extends StateNotifier<double> {
  RainPositionNotifier() : super(0.0);

  void updatePosition(double position) {
    state = position;
  }
}

class RiverpodObservable implements Observable {
  @override
  ObservableType get type => ObservableType.riverpod;

  final List<void Function(double)> _listeners = [];
  VoidCallback? _removeListener;

  ProviderContainer get container => getGlobalRiverpodContainer();

  @override
  double get value => container.read(riverpodProvider);

  @override
  set value(double value) {
    container.read(riverpodProvider.notifier).updatePosition(value);
  }

  @override
  VoidCallback subscribe(void Function(double p1) callback) {
    // Set up container listener if this is the first subscription
    if (_listeners.isEmpty) {
      final sub = container.listen<double>(
        riverpodProvider,
        (previous, next) {
          // Manually notify all listeners
          final listenersCopy = List<void Function(double)>.from(_listeners);
          for (final listener in listenersCopy) {
            listener(next);
          }
        },
        fireImmediately: false,
      );
      _removeListener = sub.close;
    }

    _listeners.add(callback);
    return () {
      _listeners.remove(callback);
      // Clean up container listener if no more subscriptions
      if (_listeners.isEmpty) {
        _removeListener?.call();
        _removeListener = null;
      }
    };
  }

  @override
  void dispose() {
    _removeListener?.call();
    _removeListener = null;
    _listeners.clear();
    // Reset the notifier state
    final notifier = container.read(riverpodProvider.notifier);
    notifier.updatePosition(0.0);
  }
}
