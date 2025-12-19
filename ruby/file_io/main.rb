require 'benchmark'

def main
  puts "Starting Ruby File I/O Benchmark"
  puts "=" * 40
  
  # Initialize elapsed_time here so it's accessible later
  elapsed_time = 0
  
  # Capture the return value of Benchmark.realtime
  elapsed_time = Benchmark.realtime do
    # Use simple paths in current directory
    input_file = 'input.txt'
    output_file = 'output.txt'
    
    # Step 1: Create test file
    puts "1. Creating/checking input file..."
    unless File.exist?(input_file)
      puts "   Creating #{input_file} with 100,000 numbers..."
      File.open(input_file, 'w') do |f|
        100_000.times { |i| f.puts(i + 1) }
      end
      puts "   File created successfully"
    else
      puts "   File already exists"
    end
    
    # Step 2: Read and process
    puts "\n2. Reading and processing file..."
    total = 0.0
    count = 0
    
    File.foreach(input_file) do |line|
      total += line.to_f
      count += 1
    end
    
    puts "   Processed #{count} lines"
    puts "   Total sum: #{'%.2f' % total}"
    puts "   Average: #{'%.2f' % (total / count)}"
    
    # Step 3: Write results
    puts "\n3. Writing results..."
    result_content = <<~RESULT
      File I/O Benchmark Results
      ==========================
      Lines processed: #{count}
      Total sum: #{'%.2f' % total}
      Average value: #{'%.2f' % (total / count)}
      Min value: 1.0
      Max value: 100000.0
      File size: #{File.size(input_file)} bytes
    RESULT
    
    File.write(output_file, result_content)
    puts "   Results written to #{output_file}"
    
    # Step 4: Create metrics
    puts "\n4. Creating metrics..."
    
    # Use elapsed_time here, but note: at this point in the block,
    # elapsed_time is still being calculated, so we can't use it yet.
    # We'll create the metrics file AFTER the benchmark block ends.
  end
  
  # Now elapsed_time contains the actual measured time
  metrics = <<~METRICS
    Performance Metrics
    ==================
    Execution time: #{'%.2f' % (elapsed_time * 1000)} ms
    Throughput: #{'%.2f' % (100000 / elapsed_time)} lines/second
    Processing speed: #{'%.2f' % (elapsed_time / 100000 * 1000)} ms/line
    Memory usage: ~#{'%.2f' % (100000 * 0.0001)} MB estimated
  METRICS
  
  File.write('metrics.txt', metrics)
  puts "   Metrics written to metrics.txt"
  
  puts "\n" + "=" * 40
  puts "✓ Benchmark completed in #{'%.2f' % (elapsed_time * 1000)} ms"
  puts "Files created in: #{Dir.pwd}"
end

main