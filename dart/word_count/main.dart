import 'dart:io';
import 'dart:math';

class WordFrequencyMetrics {
  final double executionTime;
  final int totalWords;
  final int uniqueWords;
  final String mostFrequentWord;
  final int mostFrequentCount;
  final int fileSizeBytes;

  WordFrequencyMetrics({
    required this.executionTime,
    required this.totalWords,
    required this.uniqueWords,
    required this.mostFrequentWord,
    required this.mostFrequentCount,
    required this.fileSizeBytes,
  });

  @override
  String toString() {
    return '''
Word Frequency Benchmark - Dart
==============================
Execution time: ${executionTime.toStringAsFixed(2)} ms
Total words: $totalWords
Unique words: $uniqueWords
Most frequent word: "$mostFrequentWord" ($mostFrequentCount times)
File size: $fileSizeBytes bytes
Words per second: ${(totalWords / (executionTime / 1000)).toStringAsFixed(2)}
Vocabulary richness: ${(uniqueWords / totalWords * 100).toStringAsFixed(2)}%
''';
  }
}

String generateSampleText() {
  const sampleText = '''
Lorem ipsum dolor sit amet, consectetur adipiscing elit.
Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.
Duis aute irure dolor in reprehenderit in voluptate velit esse.
Excepteur sint occaecat cupidatat non proident, sunt in culpa.
The quick brown fox jumps over the lazy dog.
This is a test of the word frequency counter.
Dart is a client-optimized language for fast apps on any platform.
Dart is developed by Google and is used to build Flutter apps.
Dart is object-oriented, class-based, garbage-collected.
''';

  // Repeat to create a larger text
  final buffer = StringBuffer();
  for (int i = 0; i < 500; i++) {
    buffer.writeln(sampleText);
  }
  return buffer.toString();
}

Future<void> createTestFile(String path) async {
  final file = File(path);
  if (await file.exists()) {
    return;
  }
  
  print('Creating test file...');
  final content = generateSampleText();
  await file.writeAsString(content);
  print('Test file created with ${content.length} characters');
}

Map<String, int> countWordFrequencies(String text) {
  final frequencies = <String, int>{};
  // Fixed regex - removed the escaped apostrophe
  final words = text.toLowerCase().split(RegExp(r'[^\w]+'));
  
  for (final word in words) {
    final cleanedWord = word.trim();
    if (cleanedWord.isNotEmpty) {
      frequencies[cleanedWord] = (frequencies[cleanedWord] ?? 0) + 1;
    }
  }
  
  return frequencies;
}

List<MapEntry<String, int>> getTopWords(Map<String, int> frequencies, int count) {
  final entries = frequencies.entries.toList();
  entries.sort((a, b) => b.value.compareTo(a.value));
  return entries.take(count).toList();
}

Future<WordFrequencyMetrics> processWordFrequency(String inputPath, String outputPath) async {
  final stopwatch = Stopwatch()..start();
  
  // Create test file if needed
  await createTestFile(inputPath);
  
  // Read file
  final inputFile = File(inputPath);
  final content = await inputFile.readAsString();
  final fileStat = await inputFile.stat();
  
  // Count word frequencies
  final frequencies = countWordFrequencies(content);
  final totalWords = frequencies.values.fold(0, (sum, count) => sum + count);
  
  // Get top 10 words
  final topWords = getTopWords(frequencies, 10);
  
  // Write results
  final outputFile = File(outputPath);
  final output = StringBuffer()
    ..writeln('Top 10 Most Frequent Words:')
    ..writeln('=' * 30)
    ..writeln();
  
  for (int i = 0; i < topWords.length; i++) {
    final entry = topWords[i];
    output.writeln('${i + 1}. "${entry.key}": ${entry.value} times');
  }
  
  await outputFile.writeAsString(output.toString());
  stopwatch.stop();
  
  return WordFrequencyMetrics(
    executionTime: stopwatch.elapsedMilliseconds.toDouble(),
    totalWords: totalWords,
    uniqueWords: frequencies.length,
    mostFrequentWord: topWords.isNotEmpty ? topWords.first.key : 'N/A',
    mostFrequentCount: topWords.isNotEmpty ? topWords.first.value : 0,
    fileSizeBytes: fileStat.size,
  );
}

Future<void> main() async {
  print('Starting Dart Word Frequency Benchmark...');
  
  // Save files in the same directory as the code
  final inputPath = 'input.txt';
  final outputPath = 'output.txt';
  final metricsPath = 'metrics.txt';
  
  try {
    final metrics = await processWordFrequency(inputPath, outputPath);
    
    // Write metrics
    final metricsFile = File(metricsPath);
    await metricsFile.writeAsString(metrics.toString());
    
    // Print results
    print('\nWord Frequency Benchmark Results:');
    print('=' * 40);
    print(metrics);
    
    // Show top words
    final outputFile = File(outputPath);
    final outputContent = await outputFile.readAsString();
    print('\nTop Words Output:');
    print(outputContent);
    
    print('\nFiles saved in current directory:');
    print('1. $inputPath - Input text file');
    print('2. $outputPath - Top 10 words');
    print('3. $metricsPath - Benchmark metrics');
    
  } catch (e) {
    print('Error during benchmark: $e');
    rethrow;
  }
}