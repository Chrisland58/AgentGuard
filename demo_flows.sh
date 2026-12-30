#!/bin/bash
# Stellar AgentGuard Demo Flows (Bash/Linux/macOS)
# This script demonstrates:
# - Whitelisting a merchant
# - Successful payment within limit
# - Failed payment (over limit or unauthorized merchant)

set -e

# Configuration
NETWORK_FLAG="testnet"
DAILY_LIMIT=1000000000  # 10 USDC with 8 decimals
PAYMENT_AMOUNT=500000000  # 5 USDC

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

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

log_output() {
    local title=$1
    local output=$2
    echo ""
    info "--- $title ---"
    echo "$output"
}

echo -e "${CYAN}=== AgentGuard Demo Flows ===${NC}\n"

# Validate inputs
if [ -z "$CONTRACT_ID" ]; then
    error "ERROR: CONTRACT_ID environment variable required"
    echo "Usage: export CONTRACT_ID='C...' OWNER_ACCOUNT='G...' AGENT_ACCOUNT='G...' MERCHANT_ACCOUNT='G...' TOKEN_CONTRACT_ID='C...' && ./demo_flows.sh"
    exit 1
fi

if [ -z "$OWNER_ACCOUNT" ] || [ -z "$AGENT_ACCOUNT" ] || [ -z "$MERCHANT_ACCOUNT" ]; then
    error "ERROR: Owner, Agent, and Merchant accounts required"
    exit 1
fi

info "Configuration:"
info "  Contract ID: $CONTRACT_ID"
info "  Owner: $OWNER_ACCOUNT"
info "  Agent: $AGENT_ACCOUNT"
info "  Merchant: $MERCHANT_ACCOUNT"
info "  Token: $TOKEN_CONTRACT_ID"
info "  Network: $NETWORK_FLAG"
info "  Daily Limit: $DAILY_LIMIT"
info "  Payment Amount: $PAYMENT_AMOUNT"

# DEMO 1: Whitelist a merchant
echo -e "\n${CYAN}=== DEMO 1: Whitelist Merchant ===${NC}"
info "Owner whitelists merchant for payments..."

whitelist_cmd="stellar contract invoke \
    --id \"$CONTRACT_ID\" \
    --source \"$OWNER_ACCOUNT\" \
    --network $NETWORK_FLAG \
    -- set_merchant \
    --merchant \"$MERCHANT_ACCOUNT\" \
    --allowed true"

info "\nCommand:"
info "$whitelist_cmd"

whitelist_output=$(eval "$whitelist_cmd" 2>&1 || true)
if [ $? -eq 0 ]; then
    success "\nMerchant whitelisted"
    log_output "Output" "$whitelist_output"
else
    warning "\nCould not execute whitelisting command. This requires a funded testnet account."
    info "Command to run manually:"
    info "$whitelist_cmd"
fi

# DEMO 2: Successful payment
echo -e "\n${CYAN}=== DEMO 2: Successful Payment ===${NC}"
info "Agent makes a payment within daily limit..."

payment_cmd="stellar contract invoke \
    --id \"$CONTRACT_ID\" \
    --source \"$AGENT_ACCOUNT\" \
    --network $NETWORK_FLAG \
    -- pay \
    --merchant \"$MERCHANT_ACCOUNT\" \
    --amount $PAYMENT_AMOUNT"

info "\nCommand:"
info "$payment_cmd"

payment_output=$(eval "$payment_cmd" 2>&1 || true)
if [ $? -eq 0 ]; then
    success "\nPayment successful"
    log_output "Output" "$payment_output"
else
    warning "\nCould not execute payment command."
    info "Command to run manually:"
    info "$payment_cmd"
fi

# DEMO 3: Failed payment (over limit)
echo -e "\n${CYAN}=== DEMO 3: Payment Over Limit (Expected Failure) ===${NC}"
info "Agent attempts payment exceeding daily limit..."

overlimit_amount=$((DAILY_LIMIT + 1))
overlimit_cmd="stellar contract invoke \
    --id \"$CONTRACT_ID\" \
    --source \"$AGENT_ACCOUNT\" \
    --network $NETWORK_FLAG \
    -- pay \
    --merchant \"$MERCHANT_ACCOUNT\" \
    --amount $overlimit_amount"

info "\nCommand:"
info "$overlimit_cmd"

overlimit_output=$(eval "$overlimit_cmd" 2>&1 || true)
if [ $? -ne 0 ]; then
    success "\nPayment correctly rejected (exceeds limit)"
    log_output "Expected Error" "$overlimit_output"
else
    error "\nPayment succeeded (should have failed!)"
    log_output "Output" "$overlimit_output"
fi

# DEMO 4: Query contract status
echo -e "\n${CYAN}=== DEMO 4: Query Contract Status ===${NC}"
info "Checking remaining daily allowance..."

status_cmd="stellar contract invoke \
    --id \"$CONTRACT_ID\" \
    --source \"$OWNER_ACCOUNT\" \
    --network $NETWORK_FLAG \
    -- remaining_allowance"

info "\nCommand:"
info "$status_cmd"

status_output=$(eval "$status_cmd" 2>&1 || true)
if [ $? -eq 0 ]; then
    success "\nQuery successful"
    log_output "Remaining Allowance" "$status_output"
else
    warning "\nCould not execute query command."
    info "Command to run manually:"
    info "$status_cmd"
fi

echo -e "\n${GREEN}=== Demo Complete ===${NC}"
echo ""
info "TESTNET ARTIFACTS (Save to README):"
info "=================================="
info "Network: Testnet"
info "Contract ID: $CONTRACT_ID"
info "Owner: $OWNER_ACCOUNT"
info "Agent: $AGENT_ACCOUNT"
info "Merchant: $MERCHANT_ACCOUNT"
info "Token: $TOKEN_CONTRACT_ID"
info "Daily Limit: $DAILY_LIMIT"
echo ""
info "Transaction Hashes:"
info "  [Set Merchant Tx]: <INSERT_HASH_HERE>"
info "  [Pay Tx]: <INSERT_HASH_HERE>"
info "  [Over Limit Tx]: <INSERT_HASH_HERE>"
echo ""
