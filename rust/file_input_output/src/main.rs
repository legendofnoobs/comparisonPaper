use std::time::Instant;
use std::fs::File;
use std::io::{BufRead, BufReader, Write};
use std::path::Path;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let start_time = Instant::now();
    
    // Define paths - using current directory
    let input_path = "input.txt";
    let output_path = "output.txt";
    let metrics_path = "metrics.txt";
    
    // Create test file if it doesn't exist
    if !Path::new(input_path).exists() {
        let mut file = File::create(input_path)?;
        for i in 1..=100_000 {
            writeln!(file, "{}", i)?;
        }
    }
    
    // Read and process file
    let file = File::open(input_path)?;
    let reader = BufReader::new(file);
    
    let mut total = 0.0;
    let mut line_count = 0;
    
    for line in reader.lines() {
        let line = line?;
        if let Ok(num) = line.parse::<f64>() {
            total += num;
            line_count += 1;
        }
    }
    
    // Write result
    let mut output_file = File::create(output_path)?;
    writeln!(output_file, "Sum: {:.2}", total)?;
    writeln!(output_file, "Lines processed: {}", line_count)?;
    
    let elapsed = start_time.elapsed();
    
    // Write metrics
    let mut metrics = File::create(metrics_path)?;
    writeln!(metrics, "File I/O Benchmark - Rust")?;
    writeln!(metrics, "========================")?;
    writeln!(metrics, "Execution time: {:.2} ms", elapsed.as_micros() as f64 / 1000.0)?;
    writeln!(metrics, "Lines processed: {}", line_count)?;
    writeln!(metrics, "Total sum: {:.2}", total)?;
    
    println!("Rust file I/O completed in {:.2} ms", elapsed.as_micros() as f64 / 1000.0);
    
    Ok(())
}