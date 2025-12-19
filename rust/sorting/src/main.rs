use std::time::Instant;
use std::fs;
use std::io::Write;
use std::path::Path;
use rand::Rng;
use sysinfo::System;

fn main() {
    let mut sys = System::new_all();
    
    // Refresh system information
    sys.refresh_all();
    
    let start_time = Instant::now();
    
    // Get current process ID
    let pid = sysinfo::get_current_pid().expect("Failed to get current PID");
    let memory_before = if let Some(process) = sys.process(pid) {
        process.memory() as u64 / 1024 // Convert bytes to KB
    } else {
        0
    };
    
    // Generate 1,000,000 random integers
    let mut rng = rand::thread_rng();
    let mut numbers: Vec<i32> = Vec::with_capacity(1_000_000);
    for _ in 0..1_000_000 {
        numbers.push(rng.gen_range(-1_000_000..1_000_000));
    }
    
    // Sort the array
    numbers.sort();
    
    // Refresh to get updated memory info
    sys.refresh_all();
    let memory_after = if let Some(process) = sys.process(pid) {
        process.memory() as u64 / 1024 // Convert bytes to KB
    } else {
        0
    };
    
    let elapsed = start_time.elapsed();
    
    // Verify sorting
    let is_sorted = numbers.windows(2).all(|w| w[0] <= w[1]);
    
    // Create results directory if it doesn't exist
    let results_dir = "results";
    if !Path::new(results_dir).exists() {
        fs::create_dir_all(results_dir).unwrap_or_else(|e| {
            eprintln!("Warning: Could not create directory '{}': {}", results_dir, e);
        });
    }
    
    // Write results
    let results_path = format!("{}/rust_results.txt", results_dir);
    let mut file = fs::File::create(&results_path).unwrap_or_else(|e| {
        panic!("Failed to create file '{}': {}", results_path, e);
    });
    
    writeln!(file, "Sorting Benchmark - Rust").unwrap();
    writeln!(file, "========================").unwrap();
    writeln!(file, "Execution time: {:.2} ms", elapsed.as_micros() as f64 / 1000.0).unwrap();
    writeln!(file, "Memory before: {} KB", memory_before).unwrap();
    writeln!(file, "Memory after: {} KB", memory_after).unwrap();
    writeln!(file, "Memory diff: {} KB", memory_after as i64 - memory_before as i64).unwrap();
    writeln!(file, "Array sorted: {}", is_sorted).unwrap();
    writeln!(file, "First element: {}", numbers[0]).unwrap();
    writeln!(file, "Last element: {}", numbers[numbers.len()-1]).unwrap();
    writeln!(file, "Array size: {}", numbers.len()).unwrap();
    
    println!("Rust sorting completed in {:.2} ms", elapsed.as_micros() as f64 / 1000.0);
    println!("Memory used: {} KB", memory_after as i64 - memory_before as i64);
    println!("Results written to: {}", results_path);
}