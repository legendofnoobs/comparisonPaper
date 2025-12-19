use std::time::Instant;
use rusqlite::Connection;
use std::fs::{self, File};
use std::io::Write;
use std::path::Path;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let start_time = Instant::now();
    
    // Define paths
    let base_dir = "rust/database";
    let db_path = format!("{}/test.db", base_dir);
    let metrics_path = format!("{}/metrics.txt", base_dir);
    
    // Create directory if it doesn't exist
    if !Path::new(base_dir).exists() {
        fs::create_dir_all(base_dir)?;
    }
    
    // Connect to SQLite database
    let mut conn = Connection::open(&db_path)?; // Added 'mut' here
    
    // Create table
    conn.execute(
        "CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL
        )",
        [],
    )?;
    
    // Clear existing data
    conn.execute("DELETE FROM users", [])?;
    
    // Insert 10,000 records
    let insert_start = Instant::now();
    let tx = conn.transaction()?;
    
    for i in 1..=10_000 {
        let name = format!("User {}", i);
        let email = format!("user{}@example.com", i);
        
        tx.execute(
            "INSERT INTO users (name, email) VALUES (?1, ?2)",
            rusqlite::params![name, email],
        )?;
    }
    
    tx.commit()?;
    let insert_time = insert_start.elapsed();
    
    // Read all records
    let read_start = Instant::now();
    let mut stmt = conn.prepare("SELECT COUNT(*) FROM users")?;
    let count: i64 = stmt.query_row([], |row| row.get(0))?;
    let read_time = read_start.elapsed();
    
    // Delete all records
    let delete_start = Instant::now();
    conn.execute("DELETE FROM users", [])?;
    let delete_time = delete_start.elapsed();
    
    let total_time = start_time.elapsed();
    
    // Write metrics
    let mut metrics = File::create(&metrics_path)?;
    writeln!(metrics, "Database Benchmark - Rust")?;
    writeln!(metrics, "========================")?;
    writeln!(metrics, "Total execution time: {:.2} ms", total_time.as_micros() as f64 / 1000.0)?;
    writeln!(metrics, "Insert time (10,000 records): {:.2} ms", insert_time.as_micros() as f64 / 1000.0)?;
    writeln!(metrics, "Read time (count): {:.2} ms", read_time.as_micros() as f64 / 1000.0)?;
    writeln!(metrics, "Delete time: {:.2} ms", delete_time.as_micros() as f64 / 1000.0)?;
    writeln!(metrics, "Records processed: {}", count)?;
    
    println!("Rust database operations completed in {:.2} ms", total_time.as_micros() as f64 / 1000.0);
    println!("Database file: {}", db_path);
    
    Ok(())
}