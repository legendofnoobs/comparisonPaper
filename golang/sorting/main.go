package main

import (
	"fmt"
	"math/rand"
	"os"
	"runtime"
	"sort"
	"time"
)

func getMemoryUsage() uint64 {
	var m runtime.MemStats
	runtime.ReadMemStats(&m)
	return m.Alloc / 1024 // Convert to KB
}

func main() {
	startTime := time.Now()
	memoryBefore := getMemoryUsage()

	// Generate 1,000,000 random integers
	rand.Seed(time.Now().UnixNano())
	numbers := make([]int, 1_000_000)
	for i := 0; i < 1_000_000; i++ {
		numbers[i] = rand.Intn(2_000_000) - 1_000_000
	}

	// Sort the array
	sort.Ints(numbers)

	memoryAfter := getMemoryUsage()
	elapsed := time.Since(startTime)

	// Verify sorting
	isSorted := sort.IntsAreSorted(numbers)

	// Write results
	file, err := os.Create("results.txt")
	if err != nil {
		panic(err)
	}
	defer file.Close()

	fmt.Fprintln(file, "Sorting Benchmark - Go")
	fmt.Fprintln(file, "=====================")
	fmt.Fprintf(file, "Execution time: %.2f ms\n", float64(elapsed.Microseconds())/1000.0)
	fmt.Fprintf(file, "Memory before: %d KB\n", memoryBefore)
	fmt.Fprintf(file, "Memory after: %d KB\n", memoryAfter)
	fmt.Fprintf(file, "Memory diff: %d KB\n", memoryAfter-memoryBefore)
	fmt.Fprintf(file, "Array sorted: %v\n", isSorted)
	if len(numbers) > 0 {
		fmt.Fprintf(file, "First element: %d\n", numbers[0])
		fmt.Fprintf(file, "Last element: %d\n", numbers[len(numbers)-1])
	}

	fmt.Printf("Go sorting completed in %.2f ms\n", float64(elapsed.Microseconds())/1000.0)
}