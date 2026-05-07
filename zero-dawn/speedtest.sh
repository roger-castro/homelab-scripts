#!/bin/bash

# =============================================================================
# speedtest.sh — Network Speed Test
# Runs a speedtest and saves results to ~/speedtestResults/
# =============================================================================

# Ensure results directory exists
mkdir -p ~/speedtestResults

# Run speedtest and save results with timestamp
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
OUTPUT_FILE=~/speedtestResults/speedtest_results_$TIMESTAMP.txt

echo ""
echo ""

speedtest-cli > "$OUTPUT_FILE"
cat "$OUTPUT_FILE" | grep -E 'Hosted|Download|Upload'

echo ""
echo "Speedtest results saved to $OUTPUT_FILE"
echo ""
echo ""
