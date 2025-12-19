package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"time"
)

func main() {
	startTime := time.Now()

	inputPath := "input.txt"
	outputPath := "output.txt"

	// Create test file if it doesn't exist
	if _, err := os.Stat(inputPath); os.IsNotExist(err) {
		file, err := os.Create(inputPath)
		if err != nil {
			panic(err)
		}
		defer file.Close()

		for i := 1; i <= 100000; i++ {
			fmt.Fprintln(file, i)
		}
	}

	// Read and process file
	file, err := os.Open(inputPath)
	if err != nil {
		panic(err)
	}
	defer file.Close()

	scanner := bufio.NewScanner(file)
	total := 0.0
	lineCount := 0

	for scanner.Scan() {
		line := scanner.Text()
		if num, err := strconv.ParseFloat(line, 64); err == nil {
			total += num
			lineCount++
		}
	}

	// Write result
	outputFile, err := os.Create(outputPath)
	if err != nil {
		panic(err)
	}
	defer outputFile.Close()

	fmt.Fprintf(outputFile, "Sum: %.2f\n", total)
	fmt.Fprintf(outputFile, "Lines processed: %d\n", lineCount)

	elapsed := time.Since(startTime)

	// Write metrics
	metricsFile, err := os.Create("metrics.txt")
	if err != nil {
		panic(err)
	}
	defer metricsFile.Close()

	fmt.Fprintln(metricsFile, "File I/O Benchmark - Go")
	fmt.Fprintln(metricsFile, "======================")
	fmt.Fprintf(metricsFile, "Execution time: %.2f ms\n", float64(elapsed.Microseconds())/1000.0)
	fmt.Fprintf(metricsFile, "Lines processed: %d\n", lineCount)
	fmt.Fprintf(metricsFile, "Total sum: %.2f\n", total)

	fmt.Printf("Go file I/O completed in %.2f ms\n", float64(elapsed.Microseconds())/1000.0)
}