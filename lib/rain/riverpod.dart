part of 'rain.dart';

class RiverpodRain extends StatelessWidget {
  const RiverpodRain({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Use UncontrolledProviderScope to connect to the global container
    return UncontrolledProviderScope(
      container: getGlobalRiverpodContainer(),
      child: Stack(
        children: [
          // Cloud at top
          Clouds(screenWidth: screenWidth),
          const Progress(),

          // Raining drops based on riverpod position
          for (int i = 0; i < rainDropCount.peek(); i++)
            Consumer(
              builder: (context, ref, child) {
                final startingLeftOffset = (screenWidth - totalRowWidth) / 2;
                final val = ref.watch(riverpodProvider);
                final row = i ~/ columns;
                final col = i % columns;
                return Positioned(
                  left: startingLeftOffset + col * (dropWidth + dropSpacing),
                  top: initialTopOffset +
                      row * dropSpacing +
                      200.0 * (1 + (val * .1)),
                  child: const Icon(
                    Icons.water_drop,
                    size: dropWidth,
                    color: Colors.blue,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
