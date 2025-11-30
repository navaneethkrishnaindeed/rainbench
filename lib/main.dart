// ignore_for_file: lines_longer_than_80_chars, prefer_const_constructors, inference_failure_on_instance_creation, avoid_print

import 'dart:async';

import 'package:context_watch/context_watch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_solidart/flutter_solidart.dart';
import 'package:rainbench/observables/observable.dart';
import 'package:rainbench/rain/rain.dart';
import 'package:rainbench/rain/solidart.dart';
import 'package:signals/signals_flutter.dart';
import 'package:state_beacon/state_beacon.dart';

final currentObservable = Beacon.writable<Observable>(beaconObservable);

Timer? timer;
final stopwatch = Stopwatch();

// Rain drop position (0-25, bottom-top)
final rainingSignal = signal(0.0);

// Bucket fill percentage (0-100)
final bucketFillBeacon = Beacon.writable(0.0);

const _rainSpeed = 0.1;

// Number of raindrops to fill bucket
final _bucketCapacity = Beacon.writable(200000);

// Number of raindrops falling
final rainDropCount = Beacon.writable(20000);

final showBeacon = Beacon.writable(false);

class ToolBar extends StatefulWidget {
  const ToolBar({super.key});

  static const rainDropCounts = {
    10000: '10k',
    20000: '20k',
    30000: '30k',
    40000: '40k',
    50000: '50k',
    60000: '75k',
    100000: '100k',
  };
  static const bucketCapacities = {
    20000: '20k',
    30000: '30k',
    50000: '50k',
    100000: '100k',
    200000: '200k',
  };
  static const List<double> rainSpeeds = [0.05, 0.1, 0.15, 0.2];

  @override
  State<ToolBar> createState() => _ToolBarState();
}

class _ToolBarState extends State<ToolBar> {
  VoidCallback? unsub;

  @override
  Widget build(BuildContext context) {
    final obs = currentObservable.watch(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _buildDropdownGroup(
            'Raindrops',
            rainDropCount.watch(context),
            ToolBar.rainDropCounts,
            (value) => rainDropCount.set(value!),
          ),
          _buildDropdownGroup(
            'Capacity',
            _bucketCapacity.watch(context),
            ToolBar.bucketCapacities,
            (value) => _bucketCapacity.set(value!),
          ),
          _buildDropdownGroupString(
            'Type',
            currentObservable.watch(context).type.name,
            Map.fromEntries(
              ObservableType.values.map((e) => MapEntry(e.name, e.name)),
            ),
            (value) {
              final observable = Observable.fromString(value);
              currentObservable.set(observable);
            },
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow, size: 18),
            label: const Text('Start'),
            onPressed: () {
              showBeacon.value = true;
              unsub?.call();
              unsub = obs.subscribe((v) {
                // print('${currentObservable.peek()} with $v');
                if (obs.value >= 25) {
                  // Reset raindrop position
                  obs.value = 0.0;

                  // Increment bucket fill
                  bucketFillBeacon.value += rainDropCount.peek();

                  if (bucketFillBeacon.value >= _bucketCapacity.peek()) {
                    stopwatch.stop(); // Stop timer when bucket full
                    timer?.cancel(); // Stop raining
                    unsub?.call(); // Stop listening to raindrop position

                    final tookSeconds =
                        stopwatch.elapsed.inMilliseconds / 1000.0;
                    final raindropsPerSecond =
                        (_bucketCapacity.peek() / tookSeconds)
                            .toStringAsFixed(2);

                    showBeacon.value = false; // Hide widgets first

                    // Print results to console
                    print('\n${'=' * 60}\n');
                    print(
                        'BENCHMARK RESULT: ${currentObservable.peek().type.name}');
                    print('${'=' * 60}\n');
                    print('Raindrops: ${rainDropCount.peek()}\n');
                    print('Bucket Capacity: ${_bucketCapacity.peek()}\n');
                    print('Time: $tookSeconds seconds\n');
                    print('Throughput: $raindropsPerSecond drops/sec\n');
                    print('${'=' * 60}\n');

                    // Defer dispose to avoid disposing during notifyListeners
                    Future.microtask(obs.dispose);

                    showDialog<AlertDialog>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Benchmark Finished!'),
                        content: Text(
                          'Time to fill bucket: $tookSeconds seconds'
                          '\n$raindropsPerSecond raindrops/sec',
                          style: const TextStyle(fontSize: 30.0),
                        ),
                      ),
                    );
                  }
                }
              });

              obs.value = 0.0;
              bucketFillBeacon.value = 0.0;
              stopwatch
                ..reset()
                ..start();

              timer?.cancel();
              timer = Timer.periodic(const Duration(milliseconds: 1), (timer) {
                // Update raindrop position
                obs.value += _rainSpeed;
              });
            },
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Reset'),
            onPressed: () {
              unsub?.call();
              timer?.cancel();
              stopwatch.reset();
              showBeacon.value = false;
              bucketFillBeacon.value = 0.0;

              // Defer dispose to avoid disposing during notifyListeners
              Future.microtask(() {
                obs.value = 0.0;
                obs.dispose();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownGroup<T>(
    String label,
    T value,
    Map<T, String> items,
    void Function(T?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          DropdownButton<T>(
            value: value,
            onChanged: onChanged,
            underline: const SizedBox(),
            items: items.entries.map((entry) {
              return DropdownMenuItem<T>(
                value: entry.key,
                child: Text(entry.value),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownGroupString(
    String label,
    String value,
    Map<String, String> items,
    void Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          DropdownButton<String>(
            value: value,
            onChanged: onChanged,
            underline: const SizedBox(),
            items: items.entries.map((entry) {
              return DropdownMenuItem<String>(
                value: entry.key,
                child: Text(entry.value),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class Progress extends StatelessWidget {
  const Progress({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Builder(
        builder: (ctx) {
          final per = bucketFillBeacon.watch(ctx) / _bucketCapacity.peek();
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Bucket Fill: ${(per * 100).toStringAsFixed(2)}%'),
              LinearProgressIndicator(
                minHeight: 20.0,
                color: Colors.blue,
                value: per,
                // value: 0.5,
              ),
            ],
          );
        },
      ),
    );
  }
}

class Clouds extends StatelessWidget {
  const Clouds({
    required this.screenWidth,
    super.key,
  });

  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: Icon(Icons.cloud, size: screenWidth / 5),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Icon(Icons.cloud, size: screenWidth / 5),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Icon(Icons.cloud, size: screenWidth / 5),
        ),
      ],
    );
  }
}

const emptyText = 'Rainbench is designed to test the throughput of '
    "different reactive libraries. It's a simple benchmark that "
    'fills a bucket with raindrops. \nEach rain drop creates a subscription '
    'and the observable gets updated every millisecond, which should trigger a '
    'rebuild of each rain drop with its new position. \nThe number of raindrops '
    'and the capacity of the bucket can be adjusted. The benchmark '
    'will run until the bucket is full. The time it takes to fill '
    'the bucket is recorded and displayed at the end of the benchmark.';

class BenchmarkPage extends StatelessWidget {
  const BenchmarkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final show = showBeacon.watch(context);
    final obs = currentObservable.watch(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final textSize = isMobile ? 16.0 : 24.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rainbench'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(isMobile ? 180 : kToolbarHeight),
          child: ToolBar(),
        ),
      ),
      body: show
          ? switch (obs.type) {
              ObservableType.beacon => BeaconRain(),
              ObservableType.beaconVN => BeaconValueNotifierRain(),
              ObservableType.signal => SignalRain(),
              ObservableType.signalWatch => SignalRainWatch(),
              ObservableType.stream => StreamRain(),
              ObservableType.contextWatchVN => ContextWatchValueNotifierRain(),
              ObservableType.valueNotifier => ValueNotifierRain(),
              ObservableType.mobx => MobXRain(),
              ObservableType.solidart => SolidartRain(),
              ObservableType.pipex => PipeXRain(),
              ObservableType.riverpod => RiverpodRain(),
              ObservableType.bloc => BlocRain(),
            }
          : SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isMobile ? double.infinity : 800,
                  ),
                  child: Text(
                    emptyText,
                    style: TextStyle(fontSize: textSize),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
    );
  }
}

void main() {
  signalsDevToolsEnabled = false;
  SolidartConfig.devToolsEnabled = false;
  runApp(
    ProviderScope(
      child: ContextWatch.root(
        child: const MaterialApp(home: BenchmarkPage()),
      ),
    ),
  );
}
