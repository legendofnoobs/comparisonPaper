import 'dart:io';
import 'dart:math';

class BenchmarkMetrics {
  final double executionTime;
  final int memoryBefore;
  final int memoryAfter;
  final bool isSorted;
  final int firstElement;
  final int lastElement;

  BenchmarkMetrics({
    required this.executionTime,
    required this.memoryBefore,
    required this.memoryAfter,
    required this.isSorted,
    required this.firstElement,
    required this.lastElement,
  });

  @override
  String toString() {
    return '''
Sorting Benchmark - Dart
=======================
Execution time: ${executionTime.toStringAsFixed(2)} ms
Memory before: $memoryBefore KB
Memory after: $memoryAfter KB
Memory diff: ${memoryAfter - memoryBefore} KB
Array sorted: $isSorted
First element: $firstElement
Last element: $lastElement
''';
  }
}

int getMemoryUsage() {
  final pid = ProcessInfo.currentRss;
  
  if (Platform.isWindows) {
    try {
      // Windows: Use WMIC to get process memory
      final result = Process.runSync(
        'wmic',
        ['process', 'where', 'processid=$pid', 'get', 'workingsetsize'],
        runInShell: true,
      );
      
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        final lines = output.split('\n');
        
        for (final line in lines) {
          final trimmed = line.trim();
          if (trimmed.isNotEmpty && trimmed[0].codeUnitAt(0) >= 48 && trimmed[0].codeUnitAt(0) <= 57) {
            // Parse the memory value (in bytes) and convert to KB
            final memoryBytes = int.tryParse(trimmed);
            if (memoryBytes != null) {
              return memoryBytes ~/ 1024; // Convert bytes to KB
            }
          }
        }
      }
    } catch (e) {
      print('Warning: Could not measure memory on Windows: $e');
    }
    
    // Fallback: Use ProcessInfo for approximate memory
    return ProcessInfo.currentRss ~/ 1024;
  } else {
    // Unix/Linux/Mac
    try {
      final result = Process.runSync(
        'ps',
        ['-o', 'rss=', '-p', '$pid'],
      );
      
      if (result.exitCode == 0) {
        final output = result.stdout.toString().trim();
        if (output.isNotEmpty) {
          return int.tryParse(output) ?? 0;
        }
      }
    } catch (e) {
      print('Warning: Could not measure memory: $e');
    }
  }
  
  return 0;
}

Future<void> main() async {
  print('Starting Dart sorting benchmark...');
  
  final stopwatch = Stopwatch()..start();
  final memoryBefore = getMemoryUsage();
  
  // Generate 1,000,000 random integers
  print('Generating 1,000,000 random integers...');
  final random = Random();
  final numbers = List<int>.generate(
    1000000,
    (_) => random.nextInt(2000000) - 1000000,
    growable: false,
  );
  
  print('Sorting array...');
  // Sort the array
  numbers.sort();
  
  final memoryAfter = getMemoryUsage();
  stopwatch.stop();
  
  print('Verifying sort order...');
  // Verify sorting - optimized check
  bool isSorted = true;
  for (int i = 1; i < numbers.length && isSorted; i++) {
    if (numbers[i] < numbers[i - 1]) {
      isSorted = false;
    }
  }
  
  // Create metrics
  final metrics = BenchmarkMetrics(
    executionTime: stopwatch.elapsedMilliseconds.toDouble(),
    memoryBefore: memoryBefore,
    memoryAfter: memoryAfter,
    isSorted: isSorted,
    firstElement: numbers.first,
    lastElement: numbers.last,
  );
  
  // Create directories if they don't exist
  final metricsDir = Directory('dart/sorting');
  if (!await metricsDir.exists()) {
    await metricsDir.create(recursive: true);
  }
  
  // Write results to file
  final file = File('dart/sorting/metrics.txt');
  await file.writeAsString(metrics.toString());
  
  // Write detailed results
  final resultsFile = File('dart/sorting/results.txt');
  final detailedResults = '''
${metrics.toString()}
--- Performance Analysis ---
Array size: ${numbers.length} elements
Sorting algorithm: TimSort (Dart's default)
Random number range: [-1,000,000, 1,000,000)
Environment: Windows
Timestamp: ${DateTime.now()}
''';
  await resultsFile.writeAsString(detailedResults);
  
  print('\n=== Benchmark Results ===');
  print('Dart sorting completed in ${stopwatch.elapsedMilliseconds} ms');
  print('Memory before: $memoryBefore KB');
  print('Memory after: $memoryAfter KB');
  print('Memory used: ${memoryAfter - memoryBefore} KB');
  print('Array sorted correctly: $isSorted');
  print('Results saved to dart/sorting/metrics.txt and dart/sorting/results.txt');
  
  // Also print first and last few elements for verification
  print('\nFirst 5 elements: ${numbers.take(5).toList()}');
  print('Last 5 elements: ${numbers.reversed.take(5).toList().reversed}');
}