#!/usr/bin/env bash
#
# Clone and build llama.cpp with ROCm + Vulkan support (gfx103x target)
#
set -euo pipefail

REPO_URL="https://github.com/ggml-org/llama.cpp.git"
BUILD_DIR="$(cd "$(dirname "$0")" && pwd)/build"
SRC_DIR="$(cd "$(dirname "$0")" && pwd)/llama.cpp"

# --- Configuration (matches existing build) ---
CMAKE_OPTIONS=(
    -DCMAKE_BUILD_TYPE=Release
    -DCMAKE_INSTALL_PREFIX=/usr/local
    -DCMAKE_HIP_PLATFORM=amd
    -DCMAKE_HIP_ARCHITECTURES="gfx1031;gfx90c"
    -DGPU_TARGETS="gfx1031;gfx90c"
    -DGPU_BUILD_TARGETS="gfx1030;gfx1031;gfx1032;gfx1034"
    -DAMDDeviceLibs_DIR=/opt/rocm/lib/cmake/AMDDeviceLibs
    -DCMAKE_HIP_COMPILER=/opt/rocm/lib/llvm/bin/clang++
    -Dhip_DIR=/opt/rocm/lib/cmake/hip

    # Backends
    -DGGML_HIP=ON
    -DGGML_VULKAN=ON
    -DGGML_CUDA=OFF
    -DGGML_METAL=OFF
    -DGGML_OPENCL=OFF
    -DGGML_SYCL=OFF
    -DGGML_WEBGPU=OFF
    -DGGML_CPU=ON
    -DGGML_HIP_GRAPHS=ON
    -DGGML_HIP_MMQ_MFMA=ON
    -DGGML_HIP_NO_VMM=ON

    # CPU / SIMD
    -DGGML_NATIVE=ON
    -DGGML_AVX=ON
    -DGGML_AVX2=ON
    -DGGML_SSE42=ON
    -DGGML_F16C=ON
    -DGGML_FMA=ON
    -DGGML_BMI2=ON
    -DGGML_ACCELERATE=ON
    -DGGML_LLAMAFILE=ON
    -DGGML_CPU_REPACK=ON
    -DGGML_OPENMP=ON
    -DGGML_CCACHE=ON

    # Build artifacts
    -DBUILD_SHARED_LIBS=ON
    -DBUILD_TESTING=ON
    -DLLAMA_BUILD_APP=ON
    -DLLAMA_BUILD_COMMON=ON
    -DLLAMA_BUILD_EXAMPLES=ON
    -DLLAMA_BUILD_SERVER=ON
    -DLLAMA_BUILD_TESTS=ON
    -DLLAMA_BUILD_TOOLS=ON
    -DLLAMA_BUILD_UI=ON
    -DLLAMA_USE_PREBUILT_UI=ON
    -DLLAMA_OPENSSL=ON

    # Disable
    -DGGML_LTO=OFF
    -DGGML_BLAS=OFF
    -DGGML_LLAMAFILE=ON
)

# --- Clone ---
git config --global --add safe.directory "$SRC_DIR" 2>/dev/null || true
if [ -d "$SRC_DIR/.git" ]; then
    echo "==> Source already cloned, pulling latest..."
    cd "$SRC_DIR"
    git fetch origin
    git reset --hard origin/master
else
    echo "==> Cloning llama.cpp..."
    git clone "$REPO_URL" "$SRC_DIR"
    cd "$SRC_DIR"
fi

# --- Clean old build ---
if [ -d "$BUILD_DIR" ]; then
    echo "==> Cleaning old build directory..."
    rm -rf "$BUILD_DIR"
fi

# --- Configure ---
echo "==> Configuring build in $BUILD_DIR..."
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

cmake "$SRC_DIR" \
    "${CMAKE_OPTIONS[@]}" \
    -GNinja

# --- Build ---
echo "==> Building (parallel, using ccache)..."
ninja -j"$(nproc)"

# --- Install ---
echo "==> Installing to $CMAKE_INSTALL_PREFIX..."
ninja install

echo ""
echo "=== Build complete ==="
echo "  Source:  $SRC_DIR"
echo "  Build:   $BUILD_DIR"
echo "  Install: /usr/local/bin"
echo ""
echo "Run: llama-server --help"
