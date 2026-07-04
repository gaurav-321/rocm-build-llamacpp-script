#!/usr/bin/env bash
#
# Interactive ROCm setup - select target, download, and install
#
set -euo pipefail

ROCM_URL="https://rocm.nightlies.amd.com/tarball-multi-arch/"
TARBALL="/tmp/therock-rocm.tar.gz"
ROCM_DIR="/opt/rocm"
FORCE=0

# Parse arguments
for arg in "$@"; do
    case $arg in
        --force)
            FORCE=1
            ;;
    esac
done

# --- 1. Check for existing ROCm ---
if [ -d "$ROCM_DIR" ] && [ "$FORCE" -eq 0 ]; then
    echo "ERROR: $ROCM_DIR already exists."
    echo "Please delete it manually before running this script:"
    echo "  sudo rm -rf $ROCM_DIR"
    echo ""
    echo "Or use --force to overwrite:"
    echo "  bash setup_rocm.sh --force"
    exit 1
fi

if [ -d "$ROCM_DIR" ] && [ "$FORCE" -eq 1 ]; then
    echo "==> --force: Removing existing $ROCM_DIR..."
    sudo rm -rf "$ROCM_DIR"
fi

# --- 2. Fetch tarball directory ---
echo "==> Fetching ROCm tarball directory..."
HTML=$(curl -sL "$ROCM_URL")

# --- 3. Show GPU targets ---
echo ""
echo "=== Select GPU Target ==="

mapfile -t RAW_TARGETS < <(echo "$HTML" | grep -oP 'therock-dist-linux-[a-z0-9X]+-[^-]*-7\.\d+\.\d+a\d+\.tar\.gz' | \
    sed 's/therock-dist-linux-//' | sed 's/-7.*//')

mapfile -t TARGETS < <(printf '%s\n' "${RAW_TARGETS[@]}" | grep -v 'tests$' | sort -u)

DISPLAY_TARGETS=("multiarch")
for t in "${TARGETS[@]}"; do
    DISPLAY_TARGETS+=("$t")
done

for i in "${!DISPLAY_TARGETS[@]}"; do
    printf "  %d. %s\n" "$((i+1))" "${DISPLAY_TARGETS[$i]}"
done

read -rp "Select target (1-${#DISPLAY_TARGETS[@]}): " target_choice

if [[ ! "$target_choice" =~ ^[0-9]+$ ]] || [ "$target_choice" -lt 1 ] || [ "$target_choice" -gt "${#DISPLAY_TARGETS[@]}" ]; then
    echo "Invalid selection."
    exit 1
fi

SELECTED_TARGET="${DISPLAY_TARGETS[$((target_choice-1))]}"
echo ""
echo "==> Selected target: $SELECTED_TARGET"

# --- 4. Show top 10 versions ---
echo ""
echo "=== Top 10 Latest Versions ==="

if [ "$SELECTED_TARGET" = "multiarch" ]; then
    GREP_PATTERN='therock-dist-linux-multiarch-7\.\d+\.\d+a\d+\.tar\.gz'
else
    if [[ "$SELECTED_TARGET" == *-all ]] || [[ "$SELECTED_TARGET" == *-dgpu ]] || [[ "$SELECTED_TARGET" == *-dcgpu ]]; then
        GREP_PATTERN="therock-dist-linux-${SELECTED_TARGET}-7\.\d+\.\d+a\d+\.tar\.gz"
    else
        GREP_PATTERN="therock-dist-linux-${SELECTED_TARGET}(-[a-z]+)?-7\.\d+\.\d+a\d+\.tar\.gz"
    fi
fi

mapfile -t VERSIONS < <(echo "$HTML" | grep -oP "$GREP_PATTERN" | sort -V | tail -10)

for i in "${!VERSIONS[@]}"; do
    printf "  %d. %s\n" "$((i+1))" "${VERSIONS[$i]}"
done

read -rp "Select version (1-10): " version_choice

if [[ ! "$version_choice" =~ ^[0-9]+$ ]] || [ "$version_choice" -lt 1 ] || [ "$version_choice" -gt 10 ]; then
    echo "Invalid selection."
    exit 1
fi

SELECTED_VERSION="${VERSIONS[$((version_choice-1))]}"
URL="https://rocm.nightlies.amd.com/tarball-multi-arch/$SELECTED_VERSION"

# --- 5. Download tarball ---
echo ""
echo "==> Downloading: $SELECTED_VERSION"
wget -q -O "$TARBALL" "$URL"
echo "    Download complete."

# --- 6. Verify tarball ---
echo "==> Verifying tarball..."
if ! gunzip -t "$TARBALL" 2>/dev/null; then
    echo "ERROR: Tarball is corrupt. Please re-download."
    rm -f "$TARBALL"
    exit 1
fi
echo "    Tarball verified."

# --- 7. Create and extract ---
echo "==> Creating $ROCM_DIR and extracting..."
sudo mkdir -p "$ROCM_DIR"
sudo tar -xzf "$TARBALL" -C "$ROCM_DIR" --strip-components=1
echo "    Extraction complete."

# --- 8. Cleanup ---
rm -f "$TARBALL"

# --- 9. Verify ---
echo ""
echo "==> ROCm installation:"
du -sh "$ROCM_DIR"
echo ""
echo "==> Verify:"
/opt/rocm/bin/hipcc --version
echo ""
echo "==> Done!"
echo "    Location: $ROCM_DIR"
echo "    Target: $SELECTED_TARGET"
echo "    Version: $SELECTED_VERSION"
