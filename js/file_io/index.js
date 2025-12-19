const fs = require('fs');
const path = require('path');
const { performance } = require('perf_hooks');

async function main() {
    const startTime = performance.now();
    const inputPath = path.join(__dirname, 'input.txt');
    const outputPath = path.join(__dirname, 'output.txt');

    // Create test file if it doesn't exist
    if (!fs.existsSync(inputPath)) {
        const lines = [];
        for (let i = 1; i <= 100000; i++) {
            lines.push(i.toString());
        }
        fs.writeFileSync(inputPath, lines.join('\n'));
    }

    // Read and process file
    const data = fs.readFileSync(inputPath, 'utf-8');
    const lines = data.split('\n');
    
    let total = 0;
    let lineCount = 0;
    
    for (const line of lines) {
        if (line.trim()) {
            const num = parseFloat(line);
            if (!isNaN(num)) {
                total += num;
                lineCount++;
            }
        }
    }

    // Write result
    const output = `Sum: ${total.toFixed(2)}\nLines processed: ${lineCount}`;
    fs.writeFileSync(outputPath, output);

    const elapsed = performance.now() - startTime;

    // Write metrics
    const metrics = `
File I/O Benchmark - JavaScript (Node.js)
==========================================
Execution time: ${elapsed.toFixed(2)} ms
Lines processed: ${lineCount}
Total sum: ${total.toFixed(2)}
    `;

    fs.writeFileSync(path.join(__dirname, 'metrics.txt'), metrics);
    console.log(`JavaScript file I/O completed in ${elapsed.toFixed(2)} ms`);
}

main();