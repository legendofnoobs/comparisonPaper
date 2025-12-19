package main

import (
	"database/sql"
	"fmt"
	"os"
	"time"

	_ "modernc.org/sqlite" // Pure Go SQLite implementation
)

func main() {
	startTime := time.Now()

	// Create directory for database
	os.MkdirAll("go/database", 0755)

	// Connect to SQLite database
	db, err := sql.Open("sqlite", "go/database/test.db")
	if err != nil {
		panic(err)
	}
	defer db.Close()

	// Create table
	_, err = db.Exec(`
		CREATE TABLE IF NOT EXISTS users (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			name TEXT NOT NULL,
			email TEXT NOT NULL
		)
	`)
	if err != nil {
		panic(err)
	}

	// Clear existing data
	_, err = db.Exec("DELETE FROM users")
	if err != nil {
		panic(err)
	}

	// Insert 10,000 records
	insertStart := time.Now()
	tx, err := db.Begin()
	if err != nil {
		panic(err)
	}

	stmt, err := tx.Prepare("INSERT INTO users (name, email) VALUES (?, ?)")
	if err != nil {
		panic(err)
	}
	defer stmt.Close()

	for i := 1; i <= 10000; i++ {
		name := fmt.Sprintf("User %d", i)
		email := fmt.Sprintf("user%d@example.com", i)
		_, err := stmt.Exec(name, email)
		if err != nil {
			panic(err)
		}
	}

	err = tx.Commit()
	if err != nil {
		panic(err)
	}
	insertTime := time.Since(insertStart)

	// Read all records
	readStart := time.Now()
	var count int
	err = db.QueryRow("SELECT COUNT(*) FROM users").Scan(&count)
	if err != nil {
		panic(err)
	}
	readTime := time.Since(readStart)

	// Delete all records
	deleteStart := time.Now()
	_, err = db.Exec("DELETE FROM users")
	if err != nil {
		panic(err)
	}
	deleteTime := time.Since(deleteStart)

	totalTime := time.Since(startTime)

	// Write metrics
	metricsFile, err := os.Create("go/database/metrics.txt")
	if err != nil {
		panic(err)
	}
	defer metricsFile.Close()

	fmt.Fprintln(metricsFile, "Database Benchmark - Go")
	fmt.Fprintln(metricsFile, "======================")
	fmt.Fprintf(metricsFile, "Total execution time: %.2f ms\n", float64(totalTime.Microseconds())/1000.0)
	fmt.Fprintf(metricsFile, "Insert time (10,000 records): %.2f ms\n", float64(insertTime.Microseconds())/1000.0)
	fmt.Fprintf(metricsFile, "Read time (count): %.2f ms\n", float64(readTime.Microseconds())/1000.0)
	fmt.Fprintf(metricsFile, "Delete time: %.2f ms\n", float64(deleteTime.Microseconds())/1000.0)
	fmt.Fprintf(metricsFile, "Records processed: %d\n", count)

	fmt.Printf("Go database operations completed in %.2f ms\n", float64(totalTime.Microseconds())/1000.0)
}