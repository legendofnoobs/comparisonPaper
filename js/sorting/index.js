const fs = require('fs');
const path = require('path');

function getMemoryUsage() {
    const used = process.memoryUsage();
    return Math.round(used.heapUsed / 1024); // KB
}

function main() {
    const startTime = performance.now();
    const memoryBefore = getMemoryUsage();

    // Generate 1,000,000 random integers
    const numbers = new Array(1000000);
    for (let i = 0; i < 1000000; i++) {
        numbers[i] = Math.floor(Math.random() * 2000000) - 1000000;
    }

    // Sort the array
    numbers.sort((a, b) => a - b);

    const memoryAfter = getMemoryUsage();
    const elapsed = performance.now() - startTime;

    // Verify sorting
    const isSorted = numbers.every((num, i, arr) => i === 0 || arr[i - 1] <= num);

    // Write results
    const resultDir = path.join(__dirname, 'results.txt');
    const content = `
Sorting Benchmark - JavaScript (Node.js)
========================================
Execution time: ${elapsed.toFixed(2)} ms
Memory before: ${memoryBefore} KB
Memory after: ${memoryAfter} KB
Memory diff: ${memoryAfter - memoryBefore} KB
Array sorted: ${isSorted}
First element: ${numbers[0]}
Last element: ${numbers[numbers.length - 1]}
    `;

    fs.writeFileSync(resultDir, content);
    console.log(`JavaScript sorting completed in ${elapsed.toFixed(2)} ms`);
}

main();