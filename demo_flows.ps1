# Stellar AgentGuard Demo Flows (PowerShell)
# This script demonstrates:
# - Whitelisting a merchant
# - Successful payment within limit
# - Failed payment (over limit or unauthorized merchant)

param(
    [string]$ContractId = "",
    [string]$OwnerAccount = "",
    [string]$AgentAccount = "",
    [string]$MerchantAccount = "",
    [string]$TokenContractId = "",
    [switch]$SkipFunding = $false
)

# Configuration
$NetworkFlag = "testnet"
$DailyLimit = 1000000000  # 10 USDC with 8 decimals
$PaymentAmount = 500000000  # 5 USDC

# Color output helpers
function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Error-Color { Write-Host $args -ForegroundColor Red }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warning-Color { Write-Host $args -ForegroundColor Yellow }

function Log-Output {
    param([string]$Title, [string]$Output)
    Write-Info "`n--- $Title ---"
    Write-Info $Output
}

Write-Info "=== AgentGuard Demo Flows ==="

# Validate inputs
if ([string]::IsNullOrEmpty($ContractId)) {
    Write-Error-Color "ERROR: Contract ID required"
    Write-Info "Usage: .\demo_flows.ps1 -ContractId 'C...' -OwnerAccount 'G...' -AgentAccount 'G...' -MerchantAccount 'G...' -TokenContractId 'C...'"
    exit 1
}

if ([string]::IsNullOrEmpty($OwnerAccount) -or [string]::IsNullOrEmpty($AgentAccount) -or [string]::IsNullOrEmpty($MerchantAccount)) {
    Write-Error-Color "ERROR: Owner, Agent, and Merchant accounts required"
    exit 1
}

Write-Info "`nConfiguration:"
Write-Info "  Contract ID: $ContractId"
Write-Info "  Owner: $OwnerAccount"
Write-Info "  Agent: $AgentAccount"
Write-Info "  Merchant: $MerchantAccount"
Write-Info "  Token: $TokenContractId"
Write-Info "  Network: $NetworkFlag"
Write-Info "  Daily Limit: $DailyLimit"
Write-Info "  Payment Amount: $PaymentAmount"

# DEMO 1: Whitelist a merchant
Write-Info "`n=== DEMO 1: Whitelist Merchant ===" 
Write-Info "Owner whitelists merchant for payments..."

$whitelistCmd = "stellar contract invoke `
    --id `"$ContractId`" `
    --source `"$OwnerAccount`" `
    --network $NetworkFlag `
    -- set_merchant `
    --merchant `"$MerchantAccount`" `
    --allowed true"

Write-Info "`nCommand:"
Write-Info $whitelistCmd

try {
    $whitelistOutput = Invoke-Expression $whitelistCmd 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Success "`n✓ Merchant whitelisted"
        Log-Output "Output" $whitelistOutput
    } else {
        Write-Error-Color "`n✗ Whitelisting failed:"
        Log-Output "Error Output" $whitelistOutput
    }
} catch {
    Write-Warning-Color "`n⚠ Could not execute whitelisting command. This requires a funded testnet account."
    Write-Info "Command to run manually:"
    Write-Info $whitelistCmd
}

# DEMO 2: Successful payment
Write-Info "`n=== DEMO 2: Successful Payment ===" 
Write-Info "Agent makes a payment within daily limit..."

$paymentCmd = "stellar contract invoke `
    --id `"$ContractId`" `
    --source `"$AgentAccount`" `
    --network $NetworkFlag `
    -- pay `
    --merchant `"$MerchantAccount`" `
    --amount $PaymentAmount"

Write-Info "`nCommand:"
Write-Info $paymentCmd

try {
    $paymentOutput = Invoke-Expression $paymentCmd 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Success "`n✓ Payment successful"
        Log-Output "Output" $paymentOutput
    } else {
        Write-Error-Color "`n✗ Payment failed:"
        Log-Output "Error Output" $paymentOutput
    }
} catch {
    Write-Warning-Color "`n⚠ Could not execute payment command."
    Write-Info "Command to run manually:"
    Write-Info $paymentCmd
}

# DEMO 3: Failed payment (over limit)
Write-Info "`n=== DEMO 3: Payment Over Limit (Expected Failure) ===" 
Write-Info "Agent attempts payment exceeding daily limit..."

$overLimitAmount = $DailyLimit + 1
$overLimitCmd = "stellar contract invoke `
    --id `"$ContractId`" `
    --source `"$AgentAccount`" `
    --network $NetworkFlag `
    -- pay `
    --merchant `"$MerchantAccount`" `
    --amount $overLimitAmount"

Write-Info "`nCommand:"
Write-Info $overLimitCmd

try {
    $overLimitOutput = Invoke-Expression $overLimitCmd 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Success "`n✓ Payment correctly rejected (exceeds limit)"
        Log-Output "Expected Error" $overLimitOutput
    } else {
        Write-Error-Color "`n✗ Payment succeeded (should have failed!)"
        Log-Output "Output" $overLimitOutput
    }
} catch {
    Write-Warning-Color "`n⚠ Could not execute command."
    Write-Info "Command to run manually:"
    Write-Info $overLimitCmd
}

# DEMO 4: Query contract status
Write-Info "`n=== DEMO 4: Query Contract Status ===" 
Write-Info "Checking remaining daily allowance..."

$statusCmd = "stellar contract invoke `
    --id `"$ContractId`" `
    --source `"$OwnerAccount`" `
    --network $NetworkFlag `
    -- remaining_allowance"

Write-Info "`nCommand:"
Write-Info $statusCmd

try {
    $statusOutput = Invoke-Expression $statusCmd 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Success "`n✓ Query successful"
        Log-Output "Remaining Allowance" $statusOutput
    } else {
        Write-Error-Color "`n✗ Query failed:"
        Log-Output "Error Output" $statusOutput
    }
} catch {
    Write-Warning-Color "`n⚠ Could not execute query command."
    Write-Info "Command to run manually:"
    Write-Info $statusCmd
}

Write-Info "`n=== Demo Complete ==="
Write-Info ""
Write-Info "TESTNET ARTIFACTS (Save to README):"
Write-Info "=================================="
Write-Info "Network: Testnet"
Write-Info "Contract ID: $ContractId"
Write-Info "Owner: $OwnerAccount"
Write-Info "Agent: $AgentAccount"
Write-Info "Merchant: $MerchantAccount"
Write-Info "Token: $TokenContractId"
Write-Info "Daily Limit: $DailyLimit"
Write-Info ""
Write-Info "Transaction Hashes:"
Write-Info "  [Set Merchant Tx]: <INSERT_HASH_HERE>"
Write-Info "  [Pay Tx]: <INSERT_HASH_HERE>"
Write-Info "  [Over Limit Tx]: <INSERT_HASH_HERE>"
Write-Info ""
