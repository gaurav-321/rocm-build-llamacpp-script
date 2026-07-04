# ROCm llama.cpp Build

Build llama.cpp with ROCm + Vulkan for AMD GPUs (gfx1030/gfx1031/gfx90c).

## Scripts

| Script | Description |
|--------|-------------|
| `setup_rocm.sh` | Install ROCm from nightlies (interactive target/version selection) |
| `build-llama.sh` | Clone + build llama.cpp (ROCm, Vulkan, HIP graphs, MMQ MFMA) |
| `examples/apex_compact_server_test_no_draft.sh` | Run server with apex-compact + ngram-mod spec decoding |
| `examples/llama-bench-apex.sh` | Bench apex-compact (pp3000, 2 runs) |

## Usage

```bash
# 1. Install ROCm
bash setup_rocm.sh              # interactive
bash setup_rocm.sh --force      # overwrite existing

# 2. Build llama.cpp
bash build-llama.sh

# 3. Run server (port as arg)
bash examples/apex_compact_server_test_no_draft.sh 8080

# 4. Run bench
bash examples/llama-bench-apex.sh
```

## Build Config

- **GPU targets**: gfx1030, gfx1031, gfx1032, gfx1034, gfx90c
- **Backends**: HIP, Vulkan, CPU (ON); CUDA/Metal/OpenCL/SYCL/WebGPU (OFF)
- **Opts**: HIP graphs, MMQ MFMA, ccache, OpenMP, llamafile, Flash Attention
- **Output**: `build/bin/` (llama-server, llama-bench, etc.)

## Models

Download from [SC117/Ornith-1.0-35B-MTP-APEX-GGUF](https://huggingface.co/SC117/Ornith-1.0-35B-MTP-APEX-GGUF):

| File | Size |
|------|------:|
| [Ornith-1.0-35B-MTP-APEX-I-Compact.gguf](https://huggingface.co/SC117/Ornith-1.0-35B-MTP-APEX-GGUF/resolve/main/Ornith-1.0-35B-MTP-APEX-I-Compact.gguf) | 17 GB |
| [mmproj-F16.gguf](https://huggingface.co/SC117/Ornith-1.0-35B-MTP-APEX-GGUF/resolve/main/mmproj-F16.gguf) | 899 MB |

```bash
# Download model + mmproj
cd /home/ubuntu/llama/models/llm
wget https://huggingface.co/SC117/Ornith-1.0-35B-MTP-APEX-GGUF/resolve/main/Ornith-1.0-35B-MTP-APEX-I-Compact.gguf

cd /home/ubuntu/llama/models/mmproj
wget https://huggingface.co/SC117/Ornith-1.0-35B-MTP-APEX-GGUF/resolve/main/mmproj-F16.gguf
```

## Benchmarks (RX 6700 XT - gfx1030)

**qwen35moe 35B.A3B Q4_K** — 15.84 GiB, 35.51B params, ROCm+Vulkan, 99 ngl, 20 nCPU-MoE, 6 threads, Q8_0 KV, FA on

| Prompt | tok/s |
|--------|------:|
| pp3000 | 786.03 ± 7.87 |
| tg128  | 40.08 ± 1.49 |

## Notes

- Build dir auto-cleaned before configure (prevents CMake cache mismatches)
- `git safe.directory` set automatically
- ROCm → `/opt/rocm`
- Binaries → `build/bin/` + `/usr/local/bin`
