use std::time::Instant;
use std::collections::HashMap;
use std::fs::{self, File};
use std::io::Write;
use std::path::Path;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let start_time = Instant::now();
    
    // Define paths
    let base_dir = "rust/word_count";
    let input_path = format!("{}/input.txt", base_dir);
    let output_path = format!("{}/output.txt", base_dir);
    let metrics_path = format!("{}/metrics.txt", base_dir);
    
    // Create directory if it doesn't exist
    if !Path::new(base_dir).exists() {
        fs::create_dir_all(base_dir)?;
    }
    
    // Create sample text if needed
    if !Path::new(&input_path).exists() {
        let sample_text = r#"Lorem ipsum dolor sit amet, consectetur adipiscing elit.
        Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
        Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.
        Duis aute irure dolor in reprehenderit in voluptate velit esse.
        Excepteur sint occaecat cupidatat non proident, sunt in culpa.
        The quick brown fox jumps over the lazy dog.
        This is a test of the word frequency counter.
        Rust is a systems programming language that runs blazingly fast.
        Memory safety without garbage collection.
        Concurrency without data races."#;
        
        fs::write(&input_path, sample_text.repeat(1000))?;
    }
    
    // Read file
    let content = fs::read_to_string(&input_path)?;
    
    // Count word frequencies
    let mut word_counts = HashMap::new();
    
    for word in content.split_whitespace() {
        let word = word.trim_matches(|c: char| !c.is_alphanumeric()).to_lowercase();
        if !word.is_empty() {
            *word_counts.entry(word).or_insert(0) += 1;
        }
    }
    
    // Get top 10 words
    let mut sorted_words: Vec<(String, usize)> = word_counts.into_iter().collect();
    sorted_words.sort_by(|a, b| b.1.cmp(&a.1));
    
    // Write results
    let mut output_file = File::create(&output_path)?;
    writeln!(output_file, "Top 10 Most Frequent Words:\n")?;
    
    for (i, (word, count)) in sorted_words.iter().take(10).enumerate() {
        writeln!(output_file, "{}. {}: {}", i + 1, word, count)?;
    }
    
    let elapsed = start_time.elapsed();
    
    // Write metrics
    let mut metrics = File::create(&metrics_path)?;
    writeln!(metrics, "Word Frequency Benchmark - Rust")?;
    writeln!(metrics, "==============================")?;
    writeln!(metrics, "Execution time: {:.2} ms", elapsed.as_micros() as f64 / 1000.0)?;
    writeln!(metrics, "Total unique words: {}", sorted_words.len())?;
    
    if let Some((top_word, top_count)) = sorted_words.first() {
        writeln!(metrics, "Most frequent word: '{}' ({} times)", top_word, top_count)?;
    }
    
    println!("Rust word count completed in {:.2} ms", elapsed.as_micros() as f64 / 1000.0);
    println!("Total unique words: {}", sorted_words.len());
    
    Ok(())
}