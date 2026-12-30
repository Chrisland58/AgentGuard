# Stellar AgentGuard Testnet Deployment Script (PowerShell)
# Prerequisites: 
#   - stellar CLI installed (https://github.com/stellar/stellar-cli/releases)
#   - testnet account with XLM funded (https://friendbot.stellar.org)
# 
# Usage:
#   .\deploy_testnet.ps1 -SourceAccount "GCMR..." -NetworkPassphrase "Test SDF Network ; September 2015"

param(
    [Parameter(Mandatory=$true)]
    [string]$SourceAccount,
    
    [Parameter(Mandatory=$false)]
    [string]$NetworkPassphrase = "Test SDF Network ; September 2015",
    
    [Parameter(Mandatory=$false)]
    [string]$RpcUrl = "https://soroban-testnet.stellar.org"
)

# Configuration
$ContractName = "agent-guard"
$NetworkFlag = "testnet"

# Color output helpers
function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Error-Color { Write-Host $args -ForegroundColor Red }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warn { Write-Host $args -ForegroundColor Yellow }

# Verify input
if ($SourceAccount -notmatch "^G[A-Z0-9]{55}$") {
    Write-Error-Color "ERROR: Invalid source account format (must be a Stellar public key starting with 'G')"
    Write-Info "Example: GCMR5J3IJVDCPJ2MFGHJKP77AAAAAAAAAAAAAAAAAAAAAAAAAAAAZQX5A"
    exit 1
}

Write-Info "=== AgentGuard Testnet Deployment ==="
Write-Info ""
Write-Info "Configuration:"
Write-Info "  Source Account: $SourceAccount"
Write-Info "  Network: $NetworkFlag"
Write-Info "  RPC URL: $RpcUrl"
Write-Info ""

# Step 1: Build the contract
Write-Info "[1/4] Building Soroban contract with 'stellar contract build'..."

# Verify stellar CLI is available
$stellarVersion = stellar --version 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Error-Color "Stellar CLI not found!"
    Write-Info "Install from: https://github.com/stellar/stellar-cli/releases"
    exit 1
}

Write-Success "✓ $stellarVersion"

# Run stellar contract build
$currentDir = Get-Location
try {
    Set-Location contracts/agent-guard
    stellar contract build
    if ($LASTEXITCODE -ne 0) {
        Write-Error-Color "Build failed!"
        exit 1
    }
    Set-Location $currentDir
} catch {
    Write-Error-Color "Build error: $_"
    Set-Location $currentDir
    exit 1
}

Write-Success "✓ Contract built successfully"

# Step 2: Find the WASM binary
Write-Info "[2/4] Locating WASM binary..."

$wasmFiles = Get-ChildItem -Path "contracts/agent-guard/target" -Recurse -Filter "*.wasm" -ErrorAction SilentlyContinue
if ($wasmFiles.Count -eq 0) {
    Write-Error-Color "ERROR: WASM binary not found in contracts/agent-guard/target"
    exit 1
}

$WasmPath = $wasmFiles[0].FullName
$wasmSize = [math]::Round($wasmFiles[0].Length / 1024, 2)
Write-Success "✓ Found: $($wasmFiles[0].Name) ($wasmSize KB)"

# Step 3: Deploy contract
Write-Info "[3/4] Deploying contract to Testnet..."

$deployOutput = stellar contract deploy `
    --wasm $WasmPath `
    --source $SourceAccount `
    --network $NetworkFlag 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Success "✓ Contract deployed successfully"
    Write-Info ""
    Write-Info "Deployment output:"
    Write-Info $deployOutput
    
    # Try to extract contract ID
    $contractIdMatch = $deployOutput -match "contract id: ([A-Za-z0-9]+)"
    if ($contractIdMatch) {
        $contractId = $matches[1]
        Write-Success "`n✓ Contract ID: $contractId"
        Write-Warn "SAVE THIS CONTRACT ID - You'll need it for initialization and demo flows"
    }
} else {
    Write-Error-Color "Deployment failed:"
    Write-Error-Color $deployOutput
    exit 1
}

# Step 4: Save deployment metadata
Write-Info "[4/4] Saving deployment metadata..."

$deploymentInfo = @{
    timestamp = Get-Date -Format "o"
    contractId = $contractId
    contractName = $ContractName
    network = $NetworkFlag
    sourceAccount = $SourceAccount
    wasmPath = $WasmPath
    wasmSize = "$wasmSize KB"
    stellarVersion = $stellarVersion
}

$deploymentInfo | ConvertTo-Json | Out-File "deployment_info.json" -Encoding UTF8
Write-Success "✓ Deployment info saved to deployment_info.json"

Write-Success "`n=== Deployment Complete ===" 
Write-Info ""
Write-Info "NEXT STEPS:"
Write-Info "==========="
Write-Info "1. Initialize the contract:"
Write-Info ""
Write-Info "   stellar contract invoke \"
Write-Info "     --id $contractId \"
Write-Info "     --source <OWNER_PUBKEY> \"
Write-Info "     --network testnet \"
Write-Info "     -- init \"
Write-Info "     --owner <OWNER_PUBKEY> \"
Write-Info "     --agent <AGENT_PUBKEY> \"
Write-Info "     --token <TOKEN_CONTRACT_ID> \"
Write-Info "     --daily_limit 1000000000"
Write-Info ""
Write-Info "2. Run demo flows:"
Write-Info ""
Write-Info "   .\demo_flows.ps1 -ContractId '$contractId' \"
Write-Info "     -OwnerAccount '<OWNER_PUBKEY>' \"
Write-Info "     -AgentAccount '<AGENT_PUBKEY>' \"
Write-Info "     -MerchantAccount '<MERCHANT_PUBKEY>' \"
Write-Info "     -TokenContractId '<TOKEN_CONTRACT_ID>'"
Write-Info ""
Write-Info "See README.md for complete setup instructions."
Write-Info ""
