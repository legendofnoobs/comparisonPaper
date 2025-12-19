import 'dart:io';
import 'dart:convert';

class FileIOMetrics {
  final double executionTime;
  final int linesProcessed;
  final double totalSum;
  final int fileSizeBytes;

  FileIOMetrics({
    required this.executionTime,
    required this.linesProcessed,
    required this.totalSum,
    required this.fileSizeBytes,
  });

  @override
  String toString() {
    return '''
File I/O Benchmark - Dart
========================
Execution time: ${executionTime.toStringAsFixed(2)} ms
Lines processed: $linesProcessed
Total sum: ${totalSum.toStringAsFixed(2)}
File size: $fileSizeBytes bytes
Average line processing time: ${(executionTime / linesProcessed).toStringAsFixed(4)} ms/line
''';
  }
}

Future<void> createTestFile(String path, int lines) async {
  final file = File(path);
  if (await file.exists()) {
    return;
  }
  
  final sink = file.openWrite();
  for (int i = 1; i <= lines; i++) {
    sink.writeln(i);
  }
  await sink.close();
}

Future<FileIOMetrics> processFile(String inputPath, String outputPath) async {
  final stopwatch = Stopwatch()..start();
  
  // Create test file if it doesn't exist
  await createTestFile(inputPath, 100000);
  
  // Read and process file
  final inputFile = File(inputPath);
  final lines = await inputFile.readAsLines();
  
  double total = 0.0;
  int validLines = 0;
  
  for (final line in lines) {
    if (line.trim().isEmpty) continue;
    
    final value = double.tryParse(line);
    if (value != null) {
      total += value;
      validLines++;
    }
  }
  
  // Write result to output file
  final outputFile = File(outputPath);
  await outputFile.writeAsString('Sum: ${total.toStringAsFixed(2)}\nLines processed: $validLines');
  
  stopwatch.stop();
  
  // Get file size
  final fileStat = await inputFile.stat();
  
  return FileIOMetrics(
    executionTime: stopwatch.elapsedMilliseconds.toDouble(),
    linesProcessed: validLines,
    totalSum: total,
    fileSizeBytes: fileStat.size,
  );
}

Future<void> main() async {
  print('Starting Dart File I/O Benchmark...');
  
  final inputPath = 'input.txt';
  final outputPath = 'output.txt';
  final metricsPath = 'metrics.txt';
  
  try {
    final metrics = await processFile(inputPath, outputPath);
    
    // Write metrics to file
    final metricsFile = File(metricsPath);
    await metricsFile.writeAsString(metrics.toString());
    
    // Print summary
    print('File I/O Benchmark completed!');
    print('Execution time: ${metrics.executionTime.toStringAsFixed(2)} ms');
    print('Lines processed: ${metrics.linesProcessed}');
    print('Total sum: ${metrics.totalSum.toStringAsFixed(2)}');
    
    // Additional performance analysis
    final throughput = (metrics.linesProcessed / metrics.executionTime) * 1000;
    print('Throughput: ${throughput.toStringAsFixed(2)} lines/second');
    
    // Verify the output file
    final outputFile = File(outputPath);
    final outputContent = await outputFile.readAsString();
    print('\nOutput file content:');
    print(outputContent);
    
  } catch (e) {
    print('Error during benchmark: $e');
  }
}