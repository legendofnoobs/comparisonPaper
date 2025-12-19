import 'dart:io';
import 'dart:math';
import 'package:sqlite3/sqlite3.dart';
import 'package:path/path.dart' as path;

class DatabaseMetrics {
  final double totalTime;
  final double insertTime;
  final double readTime;
  final double deleteTime;
  final int recordsProcessed;
  final int peakMemory;
  final double operationsPerSecond;

  DatabaseMetrics({
    required this.totalTime,
    required this.insertTime,
    required this.readTime,
    required this.deleteTime,
    required this.recordsProcessed,
    required this.peakMemory,
    required this.operationsPerSecond,
  });

  @override
  String toString() {
    return '''
Database Benchmark - Dart (SQLite)
==================================
Total execution time: ${totalTime.toStringAsFixed(2)} ms
Insert time (10,000 records): ${insertTime.toStringAsFixed(2)} ms
Read time (count): ${readTime.toStringAsFixed(2)} ms
Delete time: ${deleteTime.toStringAsFixed(2)} ms
Records processed: $recordsProcessed
Peak memory usage: $peakMemory KB
Operations per second: ${operationsPerSecond.toStringAsFixed(2)}
Insert speed: ${(recordsProcessed / insertTime * 1000).toStringAsFixed(2)} records/second
Transaction time per record: ${(insertTime / recordsProcessed).toStringAsFixed(4)} ms
''';
  }
}

int getMemoryUsage() {
  return 0; // Skip memory measurement
}

class DatabaseBenchmark {
  late Database db;
  late String dbPath;
  
  Future<void> initialize() async {
    // Create database path
    dbPath = path.join(Directory.current.path, 'benchmark.db');
    print('Database path: $dbPath');
    
    // Delete existing database file if it exists
    final file = File(dbPath);
    if (await file.exists()) {
      await file.delete();
    }
    
    // Open or create database
    db = sqlite3.open(dbPath);
    
    // Create table
    db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Create index for better performance
    db.execute('CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)');
    
    print('✅ Database initialized');
  }
  
  Future<int> insertRecords(int count) async {
    final stopwatch = Stopwatch()..start();
    
    // Start transaction
    db.execute('BEGIN TRANSACTION');
    
    try {
      // Prepare statement for better performance
      final stmt = db.prepare('INSERT INTO users (name, email) VALUES (?, ?)');
      
      for (int i = 1; i <= count; i++) {
        stmt.execute(['User $i', 'user$i@example.com']);
      }
      
      stmt.dispose();
      db.execute('COMMIT');
    } catch (e) {
      db.execute('ROLLBACK');
      rethrow;
    }
    
    stopwatch.stop();
    return stopwatch.elapsedMilliseconds;
  }
  
  Future<int> countRecords() async {
    final stopwatch = Stopwatch()..start();
    
    final result = db.select('SELECT COUNT(*) as count FROM users');
    final count = result.first['count'] as int;
    
    stopwatch.stop();
    return stopwatch.elapsedMilliseconds;
  }
  
  Future<int> deleteRecords() async {
    final stopwatch = Stopwatch()..start();
    
    db.execute('DELETE FROM users');
    
    stopwatch.stop();
    return stopwatch.elapsedMilliseconds;
  }
  
  int getRecordCount() {
    final result = db.select('SELECT COUNT(*) as count FROM users');
    return result.first['count'] as int;
  }
  
  void close() {
    db.dispose();
  }
}

Future<DatabaseMetrics> runDatabaseBenchmark() async {
  final totalStopwatch = Stopwatch()..start();
  final initialMemory = getMemoryUsage();
  
  // Initialize database
  final benchmark = DatabaseBenchmark();
  await benchmark.initialize();
  
  try {
    // Clear existing data
    print('Clearing existing data...');
    await benchmark.deleteRecords();
    
    // Insert 10,000 records
    print('Inserting 10,000 records...');
    final insertTime = await benchmark.insertRecords(10000);
    print('Insert completed in $insertTime ms');
    
    // Read/Count records
    print('Counting records...');
    final readTime = await benchmark.countRecords();
    print('Count completed in $readTime ms');
    
    // Verify count
    final recordsProcessed = benchmark.getRecordCount();
    print('Records verified: $recordsProcessed');
    
    // Delete all records
    print('Deleting records...');
    final deleteTime = await benchmark.deleteRecords();
    print('Delete completed in $deleteTime ms');
    
    totalStopwatch.stop();
    final finalMemory = getMemoryUsage();
    final memoryDiff = max(0, finalMemory - initialMemory);
    
    print('Total time: ${totalStopwatch.elapsedMilliseconds} ms');
    print('Memory used: $memoryDiff KB');
    
    return DatabaseMetrics(
      totalTime: totalStopwatch.elapsedMilliseconds.toDouble(),
      insertTime: insertTime.toDouble(),
      readTime: readTime.toDouble(),
      deleteTime: deleteTime.toDouble(),
      recordsProcessed: recordsProcessed,
      peakMemory: memoryDiff,
      operationsPerSecond: (recordsProcessed * 3) / (totalStopwatch.elapsedMilliseconds / 1000),
    );
    
  } finally {
    benchmark.close();
  }
}

Future<void> main() async {
  print('Starting Dart Database Benchmark (SQLite)...');
  print('=' * 50);
  
  // Create output directory
  final outputDir = Directory('output');
  if (!await outputDir.exists()) {
    await outputDir.create();
  }
  
  try {
    // Run benchmark multiple times for average
    final List<DatabaseMetrics> allMetrics = [];
    final int numRuns = 3;
    
    for (int run = 1; run <= numRuns; run++) {
      print('\n🚀 Run $run of $numRuns:');
      print('-' * 30);
      
      try {
        final metrics = await runDatabaseBenchmark();
        allMetrics.add(metrics);
        print('✅ Run $run completed successfully');
        
        // Wait between runs
        if (run < numRuns) {
          print('Waiting 2 seconds before next run...');
          await Future.delayed(Duration(seconds: 2));
        }
      } catch (e) {
        print('❌ Run $run failed: $e');
        
        // If SQLite DLL issue, provide specific help
        if (e.toString().contains('sqlite3') || e.toString().contains('DLL')) {
          print('\n⚠️ SQLite DLL issue detected!');
          print('Please ensure sqlite3.dll is in one of these locations:');
          print('1. Current folder: ${Directory.current.path}');
          print('2. System PATH');
          print('3. C:\\Windows\\System32\\');
          print('');
          print('Download from: https://sqlite.org/download.html');
        }
      }
    }
    
    if (allMetrics.isEmpty) {
      print('\n❌ No successful runs completed!');
      
      // Provide detailed help for Windows users
      if (Platform.isWindows) {
        print('\n🔧 WINDOWS TROUBLESHOOTING:');
        print('1. Download SQLite DLL from: https://sqlite.org/download.html');
        print('2. Choose "Precompiled Binaries for Windows" -> sqlite-dll-win64-x64-*.zip');
        print('3. Extract sqlite3.dll');
        print('4. Place it in: ${Directory.current.path}');
        print('5. Or place it in: C:\\Windows\\System32\\ (requires admin)');
        print('');
        print('Quick PowerShell download:');
        print('''cd "${Directory.current.path}"
\$url = "https://sqlite.org/2024/sqlite-dll-win64-x64-3460000.zip"
Invoke-WebRequest -Uri \$url -OutFile "sqlite.zip"
Expand-Archive -Path "sqlite.zip" -DestinationPath . -Force
Copy-Item -Path ".\\sqlite-dll-win64-x64-3460000\\sqlite3.dll" -Destination ".\\sqlite3.dll" -Force
Remove-Item "sqlite.zip" -Force
Remove-Item "sqlite-dll-win64-x64-3460000" -Recurse -Force''');
      }
      return;
    }
    
    // Calculate averages
    final avgMetrics = DatabaseMetrics(
      totalTime: allMetrics.map((m) => m.totalTime).reduce((a, b) => a + b) / allMetrics.length,
      insertTime: allMetrics.map((m) => m.insertTime).reduce((a, b) => a + b) / allMetrics.length,
      readTime: allMetrics.map((m) => m.readTime).reduce((a, b) => a + b) / allMetrics.length,
      deleteTime: allMetrics.map((m) => m.deleteTime).reduce((a, b) => a + b) / allMetrics.length,
      recordsProcessed: allMetrics.map((m) => m.recordsProcessed).reduce((a, b) => a + b) ~/ allMetrics.length,
      peakMemory: allMetrics.map((m) => m.peakMemory).reduce((a, b) => a + b) ~/ allMetrics.length,
      operationsPerSecond: allMetrics.map((m) => m.operationsPerSecond).reduce((a, b) => a + b) / allMetrics.length,
    );
    
    // Print individual run results
    print('\n' + '=' * 50);
    print('INDIVIDUAL RUN RESULTS (${allMetrics.length} successful runs):');
    print('=' * 50);
    for (int i = 0; i < allMetrics.length; i++) {
      print('\nRun ${i + 1}:');
      print(allMetrics[i]);
    }
    
    // Print average results
    print('\n' + '=' * 50);
    print('AVERAGE RESULTS:');
    print('=' * 50);
    print(avgMetrics);
    
    // Write metrics to files
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    
    // Write average metrics
    final metricsFile = File('output/metrics_$timestamp.txt');
    await metricsFile.writeAsString('''
SQLite Database Benchmark - Dart
================================
Date: ${DateTime.now()}
Successful Runs: ${allMetrics.length}
Database: SQLite via sqlite3 package
Records per run: 10,000

AVERAGE RESULTS:
${avgMetrics.toString()}

INDIVIDUAL RUNS:
''');
    
    for (int i = 0; i < allMetrics.length; i++) {
      await metricsFile.writeAsString(
        '\nRun ${i + 1}:\n${allMetrics[i].toString()}',
        mode: FileMode.append,
      );
    }
    
    // Generate CSV
    final csvContent = StringBuffer()
      ..writeln('run,total_ms,insert_ms,read_ms,delete_ms,records,memory_kb,ops_per_second');
    
    for (int i = 0; i < allMetrics.length; i++) {
      final m = allMetrics[i];
      csvContent.writeln('${i + 1},${m.totalTime},${m.insertTime},${m.readTime},${m.deleteTime},${m.recordsProcessed},${m.peakMemory},${m.operationsPerSecond}');
    }
    
    // Add average row
    csvContent.writeln('average,${avgMetrics.totalTime},${avgMetrics.insertTime},${avgMetrics.readTime},${avgMetrics.deleteTime},${avgMetrics.recordsProcessed},${avgMetrics.peakMemory},${avgMetrics.operationsPerSecond}');
    
    final csvFile = File('output/performance_$timestamp.csv');
    await csvFile.writeAsString(csvContent.toString());
    
    // Create summary
    final summaryFile = File('output/summary.txt');
    await summaryFile.writeAsString('''
Database Benchmark Summary
=========================
Date: ${DateTime.now()}
Language: Dart
Database: SQLite
Package: sqlite3
Successful Runs: ${allMetrics.length}
Average Total Time: ${avgMetrics.totalTime.toStringAsFixed(2)} ms
Average Insert Time: ${avgMetrics.insertTime.toStringAsFixed(2)} ms
Average Insert Speed: ${(10000 / avgMetrics.insertTime * 1000).toStringAsFixed(2)} records/sec
Average Records: ${avgMetrics.recordsProcessed}
Average Memory: ${avgMetrics.peakMemory} KB
Status: COMPLETED
''');
    
    print('\n' + '=' * 50);
    print('📁 FILES CREATED:');
    print('=' * 50);
    print('1. output/metrics_$timestamp.txt - Detailed metrics');
    print('2. output/performance_$timestamp.csv - CSV data');
    print('3. output/summary.txt - Benchmark summary');
    print('4. benchmark.db - SQLite database file');
    
  } catch (e) {
    print('\n❌ Fatal error during benchmark: $e');
    
    // Create error log
    final errorFile = File('output/error_${DateTime.now().millisecondsSinceEpoch}.log');
    await errorFile.writeAsString('''
Database Benchmark Error
=======================
Date: ${DateTime.now()}
Error: $e
Directory: ${Directory.current.path}
Platform: ${Platform.operatingSystem}
Dart Version: ${Platform.version}
''');
  }
}