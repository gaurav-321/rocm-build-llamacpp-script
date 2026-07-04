#!/usr/bin/env bash
set -euo pipefail

dir="/home/ubuntu/projects/rocm-build-llama/build/bin"

cd "$dir"

args=(
  -m /home/ubuntu/llama/models/llm/apex_compact.gguf
  --device rocm0
  -ngl 99
  -t 6
  -b 1024
  -ub 1024
  -np 1
  -fa on
  -ctk q8_0
  -ctv q8_0
  --n-cpu-moe 20
  -p 3000
  -r 2
)

exec ./llama-bench "${args[@]}"
