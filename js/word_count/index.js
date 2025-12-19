const fs = require('fs');
const path = require('path');
const { performance } = require('perf_hooks');

function main() {
    const startTime = performance.now();
    const inputPath = path.join(__dirname, 'input.txt');
    const outputPath = path.join(__dirname, 'output.txt');

    // Create sample text if needed
    if (!fs.existsSync(inputPath)) {
        const sampleText = `Lorem ipsum dolor sit amet, consectetur adipiscing elit.
        Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
        Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.
        Duis aute irure dolor in reprehenderit in voluptate velit esse.
        Excepteur sint occaecat cupidatat non proident, sunt in culpa.
        The quick brown fox jumps over the lazy dog.
        This is a test of the word frequency counter.
        JavaScript is a high-level, often just-in-time compiled language.
        It is a prototype-based, multi-paradigm, single-threaded, dynamic language.
        JavaScript is the programming language of the Web.`;
        
        const repeatedText = sampleText.repeat(1000);
        fs.writeFileSync(inputPath, repeatedText);
    }

    // Read file
    const content = fs.readFileSync(inputPath, 'utf-8');

    // Count word frequencies
    const wordCounts = new Map();
    const words = content.toLowerCase().match(/\b\w+\b/g) || [];

    for (const word of words) {
        wordCounts.set(word, (wordCounts.get(word) || 0) + 1);
    }

    // Get top 10 words
    const sortedWords = Array.from(wordCounts.entries())
        .sort((a, b) => b[1] - a[1])
        .slice(0, 10);

    // Write results
    let output = "Top 10 Most Frequent Words:\n\n";
    sortedWords.forEach(([word, count], index) => {
        output += `${index + 1}. ${word}: ${count}\n`;
    });

    fs.writeFileSync(outputPath, output);
    const elapsed = performance.now() - startTime;

    // Write metrics
    const metrics = `
Word Frequency Benchmark - JavaScript (Node.js)
================================================
Execution time: ${elapsed.toFixed(2)} ms
Total unique words: ${wordCounts.size}
Most frequent word: '${sortedWords[0]?.[0] || "N/A"}' (${sortedWords[0]?.[1] || 0} times)
    `;

    fs.writeFileSync(path.join(__dirname, 'metrics.txt'), metrics);
    console.log(`JavaScript word count completed in ${elapsed.toFixed(2)} ms`);
}

main();