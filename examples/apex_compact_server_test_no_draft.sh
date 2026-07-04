#!/usr/bin/env bash
set -euo pipefail

port="${1:?usage: apex_compact_server_test_no_draft.sh PORT}"
dir="/home/ubuntu/projects/rocm-build-llama/build/bin"

cd "$dir"

args=(
  -m /home/ubuntu/llama/models/llm/apex_compact.gguf
  --host 127.0.0.1
  --port "$port"
  --chat-template-file /home/ubuntu/llama/models/templates/chat_template.jinja
  --jinja
  --ctx-checkpoints 32
  --cache-ram 4096
  -c 100000
  --cache-prompt
  --mmproj /home/ubuntu/llama/models/mmproj/mmproj_q8.gguf
  #--no-mmproj-offload
  #--kv-unified
  -b 1024
  -ub 1024
  -ngl 99
  --device rocm0
  --n-cpu-moe 19
  --spec-type ngram-mod 
  --spec-ngram-mod-n-match 32 
  --spec-ngram-mod-n-min 48 
  --spec-ngram-mod-n-max 64
  -np 1
  -ctk q8_0
  -ctv q8_0
  -fa on
  --temp 0.6
  --top-p 0.95
  --min-p 0.0
  --presence-penalty 0.0
  --repeat-penalty 1.0
  --image-min-tokens 1024
  --image-max-tokens 2048
  --chat-template-kwargs '{"enable_thinking":true,"preserve_thinking":true}'
  -t 6
)

exec ./llama-server "${args[@]}"
