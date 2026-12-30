#!/bin/bash
# Stellar AgentGuard Build Script
# Uses: stellar contract build (which targets wasm32v1-none, the correct Soroban target)

set -e

echo "=== Building AgentGuard Soroban Contract ==="
echo ""

# Check for stellar CLI
if ! command -v stellar &> /dev/null; then
    echo "ERROR: Stellar CLI not found"
    echo "Install from: https://github.com/stellar/stellar-cli/releases"
    exit 1
fi

echo "Stellar CLI version:"
stellar --version
echo ""

# Build using stellar contract build (correct for Soroban wasm32v1-none)
echo "[1/2] Building contract with 'stellar contract build'..."
cd contracts/agent-guard
stellar contract build
BUILD_STATUS=$?
cd ../..

if [ $BUILD_STATUS -ne 0 ]; then
    echo "Build failed!"
    exit 1
fi

echo ""
echo "[2/2] Verifying WASM binary..."
WASM_FILE=$(find contracts/agent-guard/target -name "agent_guard.wasm" -type f | head -1)

if [ -n "$WASM_FILE" ]; then
    SIZE=$(wc -c < "$WASM_FILE")
    SIZE_KB=$((SIZE / 1024))
    echo "✓ WASM binary ready: $WASM_FILE ($SIZE_KB KB)"
else
    echo "ERROR: WASM binary not found!"
    echo "Searched: contracts/agent-guard/target/*/agent_guard.wasm"
    exit 1
fi

echo ""
echo "=== Build Complete ==="
echo ""
echo "Next steps:"
echo "  1. Test: cargo test --lib"
echo "  2. Deploy: ./deploy_testnet.sh (Linux/macOS) or .\deploy_testnet.ps1 (Windows)"
echo ""
