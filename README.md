# Rainbench - Flutter State Management Benchmark Results

A comprehensive benchmark comparing 12 different Flutter state management solutions.

## Credits

This project is inspired by and forked from the original [Rainbench by jinyus](https://github.com/jinyus/rainbench). The original benchmark concept and methodology were created to stress test reactive libraries by simulating high-frequency updates with many subscribers.

## Test Configuration

- **Raindrops**: 20,000
- **Bucket Capacity**: 50,000
- **Platform**: Android

## Results Summary

### 🏆 Performance Rankings

| Rank | State Management | Time (s) | Throughput (drops/sec) |
|------|-----------------|----------|------------------------|
| #1 🥇 | **pipe_x** | **9.82** | **5,091.65** |
| #2 🥈 | **mobx** | **18.066** | **2,767.63** |
| #3 🥉 | **state_beacon VN** | **24.008** | **2,082.64** |
| #4 | state_beacon | 25.868 | 1,932.89 |
| #5 | riverpod | 34.219 | 1,461.18 |
| #6 | value_notifier | 45.851 | 1,090.49 |
| #7 | stream | 57.415 | 870.85 |
| #8 | solidart | 62.782 | 796.41 |
| #9 | flutter_bloc | 69.254 | 721.98 |
| #10 | signals Watch | 69.328 | 721.21 |
| #11 | signals watch(context) | 87.497 | 571.45 |
| #12 | context_watch VN | 103.943 | 481.03 |

## Key Findings

### Top Performers
- **🏆 pipe_x** leads with **5,091.65 drops/sec** - The clear winner, exceptionally fast!
- **🥈 mobx** comes second with **2,767.63 drops/sec** - 55% of winner's performance
- **🥉 state_beacon VN** takes third with **2,082.64 drops/sec** - Solid performance

### Performance Tiers

**Tier 1 (Excellent)**: > 2,000 drops/sec
- pipe_x
- mobx
- state_beacon
- state_beacon VN

**Tier 2 (Good)**: 1,000 - 2,000 drops/sec
- riverpod
- value_notifier

**Tier 3 (Moderate)**: 700 - 1,000 drops/sec
- stream
- solidart
- flutter_bloc
- signals Watch

**Tier 4 (Lower)**: < 700 drops/sec
- signals watch(context)
- context_watch VN

### Speed Comparison
- **Fastest** (pipe_x): 9.82 seconds
- **Slowest** (context_watch VN): 103.943 seconds
- **Speed Difference**: pipe_x is **10.58x faster** than the slowest solution


## Benchmark Methodology

Each state management solution was tested with:
- 20,000 raindrops falling simultaneously
- Each raindrop position updated every 1ms
- Every raindrop subscribing to observable updates
- Bucket fills when 50,000 total drops are collected
- Time and throughput measured for each test

This benchmark stresses the rebuild/notification system of each state management library, testing their performance under high-frequency updates with many subscribers.

## Detailed Results

### #1 pipe_x 
```
Time: 9.82 seconds
Throughput: 5,091.65 drops/sec
```

### #2 mobx
```
Time: 18.066 seconds
Throughput: 2,767.63 drops/sec
```

### #3 state_beacon VN
```
Time: 24.008 seconds
Throughput: 2,082.64 drops/sec
```

### #4 state_beacon
```
Time: 25.868 seconds
Throughput: 1,932.89 drops/sec
```

### #5 riverpod
```
Time: 34.219 seconds
Throughput: 1,461.18 drops/sec
```

### #6 value_notifier
```
Time: 45.851 seconds
Throughput: 1,090.49 drops/sec
```

### #7 stream
```
Time: 57.415 seconds
Throughput: 870.85 drops/sec
```

### #8 solidart
```
Time: 62.782 seconds
Throughput: 796.41 drops/sec
```

### #9 flutter_bloc
```
Time: 69.254 seconds
Throughput: 721.98 drops/sec
```

### #10 signals Watch
```
Time: 69.328 seconds
Throughput: 721.21 drops/sec
```

### #11 signals watch(context)
```
Time: 87.497 seconds
Throughput: 571.45 drops/sec
```

### #12 context_watch VN
```
Time: 103.943 seconds
Throughput: 481.03 drops/sec
```

## Conclusions

1. **pipe_x** demonstrates exceptional performance, being nearly **1.84x faster** than the second-place solution
2. **mobx** and **state_beacon** variants show strong performance for high-frequency updates
3. Traditional solutions like **value_notifier** perform reasonably well
4. Context-based watching solutions tend to be slower in high-frequency scenarios
5. BLoC pattern shows moderate performance but may offer other architectural benefits

## Notes

- Results are specific to this benchmark scenario (high-frequency updates with many subscribers)
- Real-world performance may vary based on use case
- Consider other factors like API design, developer experience, and ecosystem when choosing state management
- These results focus purely on raw throughput performance

---

*Benchmark performed on Android device with Flutter*
