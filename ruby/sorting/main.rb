require 'benchmark'

# Simple memory check that works on Windows
def get_memory_mb
  if Gem.win_platform?
    # Try multiple methods for Windows
    begin
      # Method 1: Use tasklist (simpler, usually works)
      output = `tasklist /FI "PID eq #{Process.pid}" /FO CSV /NH`
      mem_str = output.split(',')[4].gsub('"', '').gsub(' K', '').to_i
      mem_str / 1024.0  # Convert KB to MB
    rescue
      # Method 2: Rough approximation
      0
    end
  else
    # Linux/Mac
    `ps -o rss= -p #{Process.pid}`.to_i / 1024.0
  end
end

def main
  puts "Ruby Sorting Benchmark (1,000,000 integers)"
  puts "=" * 50
  
  # Start timing
  start_time = Time.now
  
  # Memory before
  GC.start  # Clean up before measuring
  mem_before = get_memory_mb
  puts "Memory before: #{'%.2f' % mem_before} MB"
  
  puts "\nGenerating 1,000,000 random numbers..."
  numbers = Array.new(1_000_000) { rand(-1_000_000...1_000_000) }
  
  # Memory after generation
  mem_after_gen = get_memory_mb
  puts "Memory after generation: #{'%.2f' % mem_after_gen} MB"
  puts "Memory used by array: #{'%.2f' % (mem_after_gen - mem_before)} MB"
  
  puts "\nSorting..."
  numbers.sort!
  
  end_time = Time.now
  elapsed = end_time - start_time
  
  # Memory after sorting
  mem_after_sort = get_memory_mb
  
  puts "\nVerifying sort..."
  is_sorted = numbers.each_cons(2).all? { |a, b| a <= b }
  
  # Results
  results = <<~RESULTS
    Sorting Benchmark - Ruby
    ======================
    
    Configuration:
    - Array size: 1,000,000 integers
    - Value range: -1,000,000 to 999,999
    - Ruby version: #{RUBY_VERSION}
    
    Results:
    - Execution time: #{'%.2f' % (elapsed * 1000)} ms
    - Memory before: #{'%.2f' % mem_before} MB
    - Memory after generation: #{'%.2f' % mem_after_gen} MB  
    - Memory after sort: #{'%.2f' % mem_after_sort} MB
    - Peak memory increase: #{'%.2f' % (mem_after_gen - mem_before)} MB
    - Array sorted correctly: #{is_sorted}
    - First element: #{numbers.first}
    - Last element: #{numbers.last}
    
    Performance:
    - Speed: #{'%.0f' % (1_000_000 / elapsed)} integers per second
    - Time per element: #{'%.3f' % (elapsed / 1_000_000 * 1_000_000)} ns per element
  RESULTS
  
  puts results
  File.write('results.txt', results)
  
  puts "\n✓ Results saved to results.txt"
end

main