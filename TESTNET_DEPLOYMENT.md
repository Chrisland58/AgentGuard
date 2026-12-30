# AgentGuard Testnet Deployment Guide

**Last Updated:** December 30, 2026
**Network:** Stellar Testnet
**Status:** Ready for deployment

---

## ⚠️ IMPORTANT BUILD TARGET UPDATE

**Previous**: Used `cargo build --lib --target wasm32-unknown-unknown --release`

**Current (Correct)**: Uses `stellar contract build` which targets `wasm32v1-none`

**Why**: Newer Rust versions can pull in WASM features that the Soroban runtime rejects. The `stellar contract build` command ensures proper compilation for Soroban.

---

## Prerequisites

### 1. Install Stellar CLI
- **Latest Release**: https://github.com/stellar/stellar-cli/releases
- **Verify Installation**:
  ```bash
  stellar --version
  # Expected: stellar-cli X.Y.Z
  ```

### 2. Create Testnet Accounts
You need 3 separate accounts:
- **Owner Account**: Controls the vault
- **Agent Account**: Makes payments
- **Merchant Account**: Receives payments

### 3. Fund Accounts
- Go to: https://friendbot.stellar.org/
- Paste each public key (G...)
- Each account receives 10,000 XLM

### 4. Find Your Secret Keys
- For each account: `stellar keys list` or check your Testnet keys
- Store securely (never commit to repo)
- Stellar CLI loads keys from `~/.config/stellar/keys/<PUBKEY>`

---

## Step-by-Step Deployment

### Step 1: Build the Contract

**Using `stellar contract build` (Correct):**

```bash
cd AgentGuard

# Build using stellar contract build (wasm32v1-none target)
cd contracts/agent-guard
stellar contract build
cd ../..

# WASM output: contracts/agent-guard/target/wasm32v1-none/release/agent_guard.wasm
```

**Expected Output:**
```
Compiling agent-guard v0.1.0 (...)
   Finished `release` profile [optimized] target(s) in 2.34s
✓ WASM binary ready: contracts/agent-guard/target/.../agent_guard.wasm (145 KB)
```

### Step 2: Verify Build

```bash
ls -lh contracts/agent-guard/target/wasm32v1-none/release/agent_guard.wasm
# Expected: 145-150 KB WASM binary
```

### Step 3: Deploy Contract

**Export your Owner account first:**
```bash
export SOURCE_ACCOUNT="GCMR5J3IJVDCPJ2MFGHJKP77AAAAAAAAAAAAAAAAAAAAAAAAAAAAZQX5A"
```

**Run deployment script:**

**Windows (PowerShell):**
```powershell
.\deploy_testnet.ps1 -SourceAccount $env:SOURCE_ACCOUNT
```

**Linux/macOS (Bash):**
```bash
export SOURCE_ACCOUNT="GCMR..." && ./deploy_testnet.sh
```

**Expected Output:**
```
=== AgentGuard Testnet Deployment ===

Configuration:
  Source Account: GCMR...
  Network: testnet
  RPC URL: https://soroban-testnet.stellar.org

[1/4] Checking Stellar CLI...
✓ stellar-cli 20.5.0

[2/4] Building contract with 'stellar contract build'...
✓ Contract built successfully

[3/4] Locating WASM binary...
✓ Found: agent_guard.wasm (145 KB)

[4/4] Deploying contract to Testnet...
✓ Contract deployed successfully

Deployment output:
<stellar CLI output with transaction details>

✓ Contract ID: CCBC...
SAVE THIS CONTRACT ID - You'll need it for initialization and demo flows

=== Deployment Complete ===
```

**Save the Contract ID** (format: C...)

### Step 4: Initialize the Contract

Replace placeholders with your actual account public keys:

```bash
stellar contract invoke \
  --id CCBC... \
  --source GCMR... \
  --network testnet \
  -- init \
  --owner GCMR... \
  --agent GDAT... \
  --token CAQN... \
  --daily_limit 1000000000
```

**Parameters:**
- `--id`: Your contract ID (from Step 3)
- `--source`: Owner account that will authorize this call
- `--owner`: Owner public key (usually same as --source)
- `--agent`: Agent public key (make payments)
- `--token`: Token contract ID (Testnet USDC or similar)
- `--daily_limit`: 1000000000 = 10 USDC with 8 decimals

**Expected Output:**
```
Invoking contract function...
Transaction successful
<transaction hash>
```

**Save the transaction hash.**

### Step 5: Whitelist a Merchant

```bash
stellar contract invoke \
  --id CCBC... \
  --source GCMR... \
  --network testnet \
  -- set_merchant \
  --merchant GMER... \
  --allowed true
```

**Expected Output:**
```
Transaction successful
<transaction hash>
```

**Save the transaction hash.**

### Step 6: Fund the Contract

Before the agent can pay, transfer tokens to the contract:

```bash
# Get contract address
stellar contract info --id CCBC... --network testnet

# Transfer tokens (example using USDC)
stellar contract invoke \
  --id CTOKEN... \
  --source GCMR... \
  --network testnet \
  -- transfer \
  --from GCMR... \
  --to CCBC... \
  --amount 10000000000
```

(Adjust amount based on token decimals)

### Step 7: Run Demo Flows

**Export environment variables:**
```bash
export CONTRACT_ID="CCBC..."
export OWNER_ACCOUNT="GCMR..."
export AGENT_ACCOUNT="GDAT..."
export MERCHANT_ACCOUNT="GMER..."
export TOKEN_CONTRACT_ID="CTOKEN..."
```

**Run demo script:**

**Windows (PowerShell):**
```powershell
.\demo_flows.ps1 -ContractId $env:CONTRACT_ID `
  -OwnerAccount $env:OWNER_ACCOUNT `
  -AgentAccount $env:AGENT_ACCOUNT `
  -MerchantAccount $env:MERCHANT_ACCOUNT `
  -TokenContractId $env:TOKEN_CONTRACT_ID
```

**Linux/macOS (Bash):**
```bash
./demo_flows.sh
```

**Expected Flows:**

1. **Whitelist Merchant** ✅
   ```
   --- Whitelist Merchant ---
   ✓ Merchant whitelisted
   Output: <transaction hash>
   ```

2. **Successful Payment** ✅
   ```
   --- Successful Payment ---
   ✓ Payment successful
   Output: <transaction hash and amount>
   ```

3. **Failed Payment (Over Limit)** ❌
   ```
   --- Payment Over Limit (Expected Failure) ---
   ✓ Payment correctly rejected (exceeds limit)
   Expected Error: DailyLimitExceeded
   ```

4. **Query Remaining Allowance** ✅
   ```
   --- Query Contract Status ---
   ✓ Query successful
   Remaining Allowance: <remaining amount>
   ```

---

## Verification on Testnet Explorer

1. Go to: https://testnet.stellarexpert.com/
2. Paste each **transaction hash** in the search box
3. Verify:
   - ✅ Transaction exists on Testnet
   - ✅ Status: Successful
   - ✅ Operation details match your command

---

## Collecting Live Testnet Artifacts

After successful deployment and demo flows, collect:

```
Contract ID:        CCBC...
Owner Account:      GCMR...
Agent Account:      GDAT...
Merchant Account:   GMER...
Token Contract:     CTOKEN...

Transactions:
  Init Tx Hash:              <hash from Step 4>
  Whitelist Merchant Tx:     <hash from Step 5>
  Fund Contract Tx:          <hash from Step 6>
  Successful Payment Tx:     <hash from demo, flow 2>
  Over-Limit Payment Tx:     <hash from demo, flow 3>
```

---

## Security Best Practices

✅ **DO:**
- Use separate accounts for owner, agent, merchant
- Fund accounts with minimal XLM
- Store keys in `~/.config/stellar/keys/` (not in repo)
- Use environment variables for sensitive data
- Verify transaction hashes on explorer

❌ **DON'T:**
- Commit secret keys to git
- Use same account for owner + agent
- Hardcode addresses in scripts
- Share private keys in Slack/email
- Use mainnet keys for testing

---

## Troubleshooting

### "Build failed: wasm32v1-none not found"
- Make sure you're using `stellar contract build`, not `cargo build`
- Verify Stellar CLI is installed: `stellar --version`

### "Contract deploy failed: Account not found"
- Verify account public key is correct format (G...)
- Verify account is funded on Testnet
- Check: https://testnet.stellarexpert.com/

### "Merchant not allowed"
- Make sure to run `set_merchant` with `--allowed true`
- Verify merchant address matches the payment recipient

### "Daily limit exceeded"
- Payment amount exceeds remaining daily allowance
- Try smaller amount or wait for UTC day reset
- Query `remaining_allowance()` to check balance

### "Invalid amount"
- Amount must be > 0
- Use correct decimals (usually 8 for USDC)

---

## Example: Full Deployment Walkthrough

```bash
# 1. Setup
export SOURCE_ACCOUNT="GCMR5J3IJVDCPJ2MFGHJKP77..."
export OWNER="$SOURCE_ACCOUNT"
export AGENT="GDAT123..."
export MERCHANT="GMER456..."
export TOKEN="CBVG234..."
export DAILY_LIMIT="1000000000"

# 2. Build
cd AgentGuard/contracts/agent-guard
stellar contract build
cd ../..

# 3. Deploy
./deploy_testnet.sh
# Save: CCBC123... (contract ID)

# 4. Initialize
stellar contract invoke \
  --id CCBC123... \
  --source $OWNER \
  --network testnet \
  -- init \
  --owner $OWNER \
  --agent $AGENT \
  --token $TOKEN \
  --daily_limit $DAILY_LIMIT
# Save tx hash

# 5. Whitelist merchant
stellar contract invoke \
  --id CCBC123... \
  --source $OWNER \
  --network testnet \
  -- set_merchant \
  --merchant $MERCHANT \
  --allowed true
# Save tx hash

# 6. Fund contract
stellar contract invoke \
  --id $TOKEN \
  --source $OWNER \
  --network testnet \
  -- transfer \
  --from $OWNER \
  --to CCBC123... \
  --amount 10000000000
# Save tx hash

# 7. Demo
export CONTRACT_ID="CCBC123..."
./demo_flows.sh
# Verify 4 demo flows execute correctly
# Save all tx hashes
```

---

## Next Steps

1. ✅ Collect all transaction hashes
2. ✅ Verify each on Testnet explorer
3. ✅ Update README.md "Testnet Artifacts" section
4. ✅ Prepare for submission

---

## Submission Checklist

Before submitting to Stellar Hacks: Full Orbit:

- [ ] Contract deployed to Testnet (Contract ID collected)
- [ ] Init transaction successful (hash collected)
- [ ] Merchant whitelist successful (hash collected)
- [ ] Payment successful (hash collected)
- [ ] Over-limit payment rejected (hash collected)
- [ ] All transaction hashes verified on explorer
- [ ] README.md updated with live artifacts
- [ ] No hardcoded paths in scripts
- [ ] No secret keys in repo
- [ ] All demo flows work end-to-end

---

**Ready? Start with: `export SOURCE_ACCOUNT="GCMR..." && ./deploy_testnet.sh`**
