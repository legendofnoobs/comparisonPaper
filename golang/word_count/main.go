package main

import (
	"fmt"
	"io/ioutil"
	"os"
	"regexp"
	"sort"
	"strings"
	"time"
)

type WordCount struct {
	Word  string
	Count int
}

type ByCount []WordCount

func (a ByCount) Len() int           { return len(a) }
func (a ByCount) Swap(i, j int)      { a[i], a[j] = a[j], a[i] }
func (a ByCount) Less(i, j int) bool { return a[i].Count > a[j].Count }

func main() {
	startTime := time.Now()

	inputPath := "input.txt"
	outputPath := "output.txt"

	// Create sample text if needed
	if _, err := os.Stat(inputPath); os.IsNotExist(err) {
		sampleText := `Lorem ipsum dolor sit amet, consectetur adipiscing elit.
		Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
		Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.
		Duis aute irure dolor in reprehenderit in voluptate velit esse.
		Excepteur sint occaecat cupidatat non proident, sunt in culpa.
		The quick brown fox jumps over the lazy dog.
		This is a test of the word frequency counter.
		Go is a statically typed, compiled programming language.
		Designed at Google by Robert Griesemer, Rob Pike, and Ken Thompson.
		Go is expressive, concise, clean, and efficient.`

		repeatedText := strings.Repeat(sampleText, 1000)
		if err := ioutil.WriteFile(inputPath, []byte(repeatedText), 0644); err != nil {
			panic(err)
		}
	}

	// Read file
	content, err := ioutil.ReadFile(inputPath)
	if err != nil {
		panic(err)
	}

	// Count word frequencies
	wordCounts := make(map[string]int)
	re := regexp.MustCompile(`[a-zA-Z0-9']+`)
	words := re.FindAllString(strings.ToLower(string(content)), -1)

	for _, word := range words {
		wordCounts[word]++
	}

	// Convert to slice and sort
	var counts []WordCount
	for word, count := range wordCounts {
		counts = append(counts, WordCount{Word: word, Count: count})
	}
	sort.Sort(ByCount(counts))

	// Write results
	outputFile, err := os.Create(outputPath)
	if err != nil {
		panic(err)
	}
	defer outputFile.Close()

	fmt.Fprintln(outputFile, "Top 10 Most Frequent Words:\n")
	for i := 0; i < 10 && i < len(counts); i++ {
		fmt.Fprintf(outputFile, "%d. %s: %d\n", i+1, counts[i].Word, counts[i].Count)
	}

	elapsed := time.Since(startTime)

	// Write metrics
	metricsFile, err := os.Create("metrics.txt")
	if err != nil {
		panic(err)
	}
	defer metricsFile.Close()

	fmt.Fprintln(metricsFile, "Word Frequency Benchmark - Go")
	fmt.Fprintln(metricsFile, "=============================")
	fmt.Fprintf(metricsFile, "Execution time: %.2f ms\n", float64(elapsed.Microseconds())/1000.0)
	fmt.Fprintf(metricsFile, "Total unique words: %d\n", len(counts))
	if len(counts) > 0 {
		fmt.Fprintf(metricsFile, "Most frequent word: '%s' (%d times)\n", counts[0].Word, counts[0].Count)
	}

	fmt.Printf("Go word count completed in %.2f ms\n", float64(elapsed.Microseconds())/1000.0)
}