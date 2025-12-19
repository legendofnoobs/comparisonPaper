require 'benchmark'

def main
  puts "Ruby Word Count Benchmark"
  puts "=" * 40
  
  # First, let's see what directory we're in
  puts "Working in directory: #{Dir.pwd}"
  
  # Create paths in current directory
  input_file = 'wordcount_input.txt'
  output_file = 'wordcount_output.txt'
  metrics_file = 'wordcount_metrics.txt'
  
  # Variable to hold elapsed time
  elapsed = 0
  
  elapsed = Benchmark.realtime do
    # Step 1: Create sample text
    puts "\n1. Creating sample text..."
    unless File.exist?(input_file)
      sample_text = <<~TEXT
        Lorem ipsum dolor sit amet, consectetur adipiscing elit.
        Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
        Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.
        Duis aute irure dolor in reprehenderit in voluptate velit esse.
        Excepteur sint occaecat cupidatat non proident, sunt in culpa.
        The quick brown fox jumps over the lazy dog.
        This is a test of the word frequency counter.
        Ruby is an interpreted, high-level, general-purpose programming language.
        Ruby was designed with an emphasis on programming productivity and simplicity.
        In Ruby, everything is an object, including primitive data types.
      TEXT
      
      # Create larger text for better benchmarking
      puts "   Generating 1000x repetition of sample text..."
      File.write(input_file, sample_text * 1000)
      puts "   Created #{input_file} (#{File.size(input_file)} bytes)"
    else
      puts "   Using existing #{input_file} (#{File.size(input_file)} bytes)"
    end
    
    # Step 2: Process the file
    puts "\n2. Processing file..."
    
    # Read the entire file at once
    content = File.read(input_file).downcase
    word_counts = Hash.new(0)
    
    # Count words using scan with word boundary regex
    words = content.scan(/\b\w+\b/)
    words.each do |word|
      word_counts[word] += 1
    end
    
    puts "   Found #{words.count} total words"
    puts "   Found #{word_counts.size} unique words"
    
    # Step 3: Get top 10 words
    puts "\n3. Finding top 10 words..."
    top_words = word_counts.sort_by { |_, count| -count }.first(10)
    
    # Display top words
    puts "   Top words:"
    top_words.each_with_index do |(word, count), i|
      puts "     #{i+1}. '#{word}': #{count}"
    end
    
    # Step 4: Write output
    puts "\n4. Writing results..."
    output_content = "WORD FREQUENCY ANALYSIS\n"
    output_content += "=" * 25 + "\n\n"
    output_content += "Total words: #{words.count}\n"
    output_content += "Unique words: #{word_counts.size}\n\n"
    output_content += "TOP 10 MOST FREQUENT WORDS:\n"
    output_content += "-" * 30 + "\n"
    
    top_words.each_with_index do |(word, count), i|
      percentage = (count.to_f / words.count * 100).round(2)
      output_content += "#{i+1}. #{word.ljust(15)} #{count.to_s.rjust(6)} (#{percentage}%)\n"
    end
    
    File.write(output_file, output_content)
    puts "   Results written to #{output_file}"
  end
  
  # Step 5: Create metrics (outside the Benchmark block)
  puts "\n5. Creating metrics..."
  metrics_content = <<~METRICS
    WORD COUNT BENCHMARK - RUBY
    ===========================
    
    Performance Summary:
    - Execution time: #{'%.2f' % (elapsed * 1000)} ms
    - Processing speed: #{'%.2f' % (File.size(input_file) / elapsed / 1024)} KB/s
    
    File Information:
    - Input file: #{input_file}
    - Output file: #{output_file}
    - Input size: #{File.size(input_file)} bytes
    - Output size: #{File.size(output_file)} bytes
    
    Text Statistics:
    - Lines in input: #{File.read(input_file).lines.count}
    - Characters in input: #{File.read(input_file).size}
    
    Generated: #{Time.now}
  METRICS
  
  File.write(metrics_file, metrics_content)
  puts "   Metrics written to #{metrics_file}"
  
  puts "\n" + "=" * 40
  puts "✓ Benchmark completed!"
  puts "Time: #{'%.2f' % (elapsed * 1000)} ms"
  puts "Files created in current directory"
end

main