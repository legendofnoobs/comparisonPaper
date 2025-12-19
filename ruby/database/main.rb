require 'benchmark'
require 'sqlite3'
require 'fileutils'

def main
  puts "Database Operations Benchmark"
  puts "=" * 50
  
  # Initialize variables to hold timing results
  total_elapsed = 0
  insert_time = 0
  read_time = 0
  delete_time = 0
  
  # Get the current directory where the script is running
  current_dir = Dir.pwd
  puts "Current directory: #{current_dir}"
  
  # Database file will be created in the current directory
  db_file = 'test.db'
  db_path = File.join(current_dir, db_file)
  puts "Database will be created at: #{db_path}"
  
  # Remove old database file if it exists
  if File.exist?(db_path)
    puts "Removing old database file..."
    File.delete(db_path)
  end
  
  # Measure total time
  total_elapsed = Benchmark.realtime do
    # Connect to SQLite database
    begin
      db = SQLite3::Database.new(db_path)
      
      # Enable some performance optimizations
      db.execute("PRAGMA synchronous = OFF")
      db.execute("PRAGMA journal_mode = MEMORY")
      db.execute("PRAGMA cache_size = 10000")
      
      # Create table
      puts "1. Creating table..."
      db.execute(<<~SQL)
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL
        )
      SQL
      
      # Clear existing data (though table should be empty)
      db.execute('DELETE FROM users')
      
      # Insert 10,000 records
      puts "2. Inserting 10,000 records..."
      insert_time = Benchmark.realtime do
        db.transaction do
          1.upto(10_000) do |i|
            db.execute('INSERT INTO users (name, email) VALUES (?, ?)', 
                      ["User #{i}", "user#{i}@example.com"])
          end
        end
      end
      
      puts "3. Reading records..."
      read_time = Benchmark.realtime do
        count = db.get_first_value('SELECT COUNT(*) FROM users')
        puts "   Counted #{count} records"
        
        # Sample query
        sample = db.execute('SELECT name, email FROM users LIMIT 3')
        puts "   Sample: #{sample.inspect}"
      end
      
      puts "4. Deleting records..."
      delete_time = Benchmark.realtime do
        db.execute('DELETE FROM users')
      end
      
      # Verify deletion
      final_count = db.get_first_value('SELECT COUNT(*) FROM users')
      puts "5. Verification - records left: #{final_count}"
      
      db.close
      
    rescue SQLite3::Exception => e
      puts "SQLite Error: #{e.message}"
      return
    end
  end
  
  # Now create metrics AFTER all timing is complete
  puts "\n6. Creating metrics..."
  
  # Check if database file was created
  db_file_exists = File.exist?(db_path)
  db_file_size = db_file_exists ? File.size(db_path) : 0
  
  metrics = <<~METRICS
    Database Benchmark - Ruby (SQLite3)
    ===================================
    
    Execution Times:
    - Total time: #{'%.2f' % (total_elapsed * 1000)} ms
    - Insert time (10,000 records): #{'%.2f' % (insert_time * 1000)} ms
    - Read time (count query): #{'%.2f' % (read_time * 1000)} ms
    - Delete time (10,000 records): #{'%.2f' % (delete_time * 1000)} ms
    
    Performance Metrics:
    - Insert speed: #{'%.2f' % (10000 / insert_time)} records/second
    - Read speed: #{'%.2f' % (10000 / read_time)} records/second
    - Delete speed: #{'%.2f' % (10000 / delete_time)} records/second
    
    Configuration:
    - Database: SQLite3
    - Records: 10,000
    - Database file: #{db_file}
    - File exists: #{db_file_exists ? 'Yes' : 'No'}
    - File size: #{db_file_size} bytes
    - Location: #{current_dir}
    
    Timestamp: #{Time.now}
  METRICS
  
  # Save metrics in current directory
  metrics_file = 'database_metrics.txt'
  File.write(metrics_file, metrics)
  puts "Metrics saved to: #{metrics_file}"
  
  # Show file info
  if db_file_exists
    puts "Database file created: #{db_file} (#{db_file_size} bytes)"
  end
  
  puts "\n" + "=" * 50
  puts "✓ Benchmark completed in #{'%.2f' % (total_elapsed * 1000)} ms"
  puts "Files in current directory:"
  Dir.glob('*.{db,txt}').each { |f| puts "  - #{f}" }
end

main