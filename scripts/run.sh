#!/bin/bash
# run.sh — run one build step, save its full output, and time it.
# Usage:  ./run.sh <name> <command...>
# Example: ./run.sh binutils-pass1 bash packages/ch5-binutils-pass1.sh
set -o pipefail
name="$1"; shift
outdir="$(dirname "$0")/../build-output"
mkdir -p "$outdir"
log="$outdir/$(date +%Y%m%d-%H%M%S)-$name.log"
echo ">>> $name started $(date)" | tee "$log"
start=$(date +%s)
"$@" 2>&1 | tee -a "$log"
status=$?
end=$(date +%s)
echo ">>> $name finished: exit=$status, time=$(( (end-start)/60 )) min $(( (end-start)%60 )) s" | tee -a "$log"
exit $status
