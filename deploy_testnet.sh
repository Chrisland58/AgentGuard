#!/bin/bash
# Stellar AgentGuard Testnet Deployment Script (Bash/Linux/macOS)
# Prerequisites: 
#   - stellar CLI installed (https://github.com/stellar/stellar-cli/releases)
#   - testnet account with XLM funded (https://friendbot.stellar.org)
#
# Usage:
#   export SOURCE_ACCOUNT="GCMR..." && ./deploy_testnet.sh

set -e  # Exit on error

# Configuration
CONTRACT_NAME="agent-guard"
NETWORK_FLAG="testnet"
RPC_URL="https://soroban-testnet.stellar.org"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Helper functions
success() {
    echo -e "${GREEN}✓ $1${NC}"
}

error() {
    echo -e "${RED}✗ $1${NC}"
}

info() {
    echo -e "${CYAN}$1${NC}"
}

warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

echo -e "${CYAN}=== AgentGuard Testnet Deployment ===${NC}\n"

# Verify input
if [ -z "$SOURCE_ACCOUNT" ]; then
    error "ERROR: SOURCE_ACCOUNT environment variable not set"
    echo "Usage: export SOURCE_ACCOUNT='GCMR...' && ./deploy_testnet.sh"
    exit 1
fi

if ! [[ "$SOURCE_ACCOUNT" =~ ^G[A-Z0-9]{55}$ ]]; then
    error "ERROR: Invalid source account format (must be a Stellar public key starting with 'G')"
    echo "Example: GCMR5J3IJVDCPJ2MFGHJKP77AAAAAAAAAAAAAAAAAAAAAAAAAAAAZQX5A"
    exit 1
fi

info "Configuration:"
info "  Source Account: $SOURCE_ACCOUNT"
info "  Network: $NETWORK_FLAG"
info "  RPC URL: $RPC_URL"
info ""

# Step 1: Check Stellar CLI
info "[1/4] Checking Stellar CLI..."
if ! command -v stellar &> /dev/null; then
    error "Stellar CLI not found"
    echo "Install from: https://github.com/stellar/stellar-cli/releases"
    exit 1
fi

stellar_version=$(stellar --version)
success "$stellar_version"

# Step 2: Build the contract using 'stellar contract build'
info "[2/4] Building contract with 'stellar contract build'..."

cd contracts/agent-guard
stellar contract build
BUILD_STATUS=$?
cd ../..

if [ $BUILD_STATUS -ne 0 ]; then
    error "Build failed!"
    exit 1
fi

success "Contract built successfully"

# Step 3: Find WASM binary
info "[3/4] Locating WASM binary..."

WASM_FILE=$(find contracts/agent-guard/target -name "*.wasm" -type f | head -1)

if [ -z "$WASM_FILE" ]; then
    error "WASM binary not found in contracts/agent-guard/target"
    exit 1
fi

WASM_SIZE=$(du -h "$WASM_FILE" | cut -f1)
success "Found: $(basename "$WASM_FILE") ($WASM_SIZE)"

# Step 4: Deploy contract
info "[4/4] Deploying contract to Testnet..."

deploy_output=$(stellar contract deploy \
    --wasm "$WASM_FILE" \
    --source "$SOURCE_ACCOUNT" \
    --network "$NETWORK_FLAG" 2>&1)

if [ $? -eq 0 ]; then
    success "Contract deployed successfully"
    info ""
    info "Deployment output:"
    echo "$deploy_output"
    
    # Extract contract ID - look for the actual contract address
    contract_id=$(echo "$deploy_output" | grep -i "contract" | head -1 | awk '{print $NF}' | tr -d '\r')
    if [ -n "$contract_id" ]; then
        success "\nContract ID: $contract_id"
        warning "SAVE THIS CONTRACT ID - You'll need it for initialization and demo flows"
    fi
else
    error "Deployment failed:"
    echo "$deploy_output"
    exit 1
fi

# Save deployment metadata
{
    echo "timestamp=$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
    echo "contractId=$contract_id"
    echo "contractName=$CONTRACT_NAME"
    echo "network=$NETWORK_FLAG"
    echo "sourceAccount=$SOURCE_ACCOUNT"
    echo "wasmPath=$WASM_FILE"
    echo "wasmSize=$WASM_SIZE"
    echo "stellarVersion=$stellar_version"
} > deployment_info.env

success "Deployment info saved to deployment_info.env"

echo -e "\n${GREEN}=== Deployment Complete ===${NC}"
echo ""
info "NEXT STEPS:"
info "==========="
info "1. Initialize the contract:"
echo ""
info "   stellar contract invoke \\"
info "     --id $contract_id \\"
info "     --source <OWNER_PUBKEY> \\"
info "     --network testnet \\"
info "     -- init \\"
info "     --owner <OWNER_PUBKEY> \\"
info "     --agent <AGENT_PUBKEY> \\"
info "     --token <TOKEN_CONTRACT_ID> \\"
info "     --daily_limit 1000000000"
echo ""
info "2. Run demo flows:"
echo ""
info "   export CONTRACT_ID='$contract_id'"
info "   export OWNER_ACCOUNT='<OWNER_PUBKEY>'"
info "   export AGENT_ACCOUNT='<AGENT_PUBKEY>'"
info "   export MERCHANT_ACCOUNT='<MERCHANT_PUBKEY>'"
info "   export TOKEN_CONTRACT_ID='<TOKEN_CONTRACT_ID>'"
info "   ./demo_flows.sh"
echo ""
info "See README.md for complete setup instructions."
echo ""
