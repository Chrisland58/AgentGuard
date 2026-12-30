# AgentGuard Testnet Deployment - Proof Collection Guide

**Purpose:** Collect live on-chain evidence (Contract ID, transaction hashes) to prove AgentGuard works
**Network:** Stellar Testnet (Test SDF Network ; September 2015)
**Completion Time:** 20-30 minutes
**Output:** Real contract ID + transaction hashes to put in README.md

---

## Prerequisites Checklist

Before starting, verify you have:

```bash
# 1. Stellar CLI installed
stellar --version
# Expected: stellar-cli 20.5.0 (or later)

# 2. Rust installed
rustc --version
# Expected: rustc 1.70+ (soroban contract build requires this)

# 3. Three Testnet accounts created (save public keys!)
# - Owner account: GCMR... (will initialize and control vault)
# - Agent account: GDAT... (will make payments)
# - Merchant account: GMER... (will receive payment)

# 4. Each account funded via friendbot
# Go to: https://friendbot.stellar.org/
# Paste each public key → Each gets 10,000 XLM
```

---

## Step 1: Build the Contract

```bash
cd c:\Users\HomePC\Downloads\DRIPS\ PRPJECT\AgentGuard

# Using correct target (stellar contract build)
cd contracts/agent-guard
stellar contract build
cd ../..
```

**Expected Output:**
```
Compiling agent-guard v0.1.0
   Finished `release` profile [optimized] target(s) in 2.34s

✓ WASM binary ready: contracts/agent-guard/target/.../agent_guard.wasm (145 KB)
```

**Verify WASM binary exists:**
```bash
# Should find exactly one .wasm file
find contracts/agent-guard/target -name "agent_guard.wasm" -type f
# Output: contracts/agent-guard/target/wasm32v1-none/release/agent_guard.wasm
```

---

## Step 2: Deploy Contract to Testnet

**Export your Owner account:**
```bash
# Windows PowerShell
$env:SOURCE_ACCOUNT = "GCMR5J3IJVDCPJ2MFGHJKP77AAAAAAAAAAAAAAAAAAAAAAAAAAAAZQX5A"

# Or Linux/macOS bash
export SOURCE_ACCOUNT="GCMR5J3IJVDCPJ2MFGHJKP77AAAAAAAAAAAAAAAAAAAAAAAAAAAAZQX5A"
```

**Run deployment script:**
```bash
# Windows PowerShell
.\deploy_testnet.ps1 -SourceAccount $env:SOURCE_ACCOUNT

# Linux/macOS bash
./deploy_testnet.sh
```

**Expected Output:**
```
=== AgentGuard Testnet Deployment ===

Configuration:
  Source Account: GCMR5J3IJVDCPJ2MFGHJKP77...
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
<stellar CLI transaction details>

✓ Contract ID: CCBC123DEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
SAVE THIS CONTRACT ID - You'll need it for initialization and demo flows
```

**📝 SAVE THIS:**
```
CONTRACT_ID=CCBC...
```

---

## Step 3: Initialize the Contract

Replace placeholders with your actual account public keys:

```bash
stellar contract invoke \
  --id CCBC... \
  --source GCMR... \
  --network testnet \
  -- init \
  --owner GCMR... \
  --agent GDAT... \
  --token CAQN5P... \
  --daily_limit 1000000000
```

**Parameters (use your actual values):**
- `--id`: Your deployed Contract ID (from Step 2)
- `--source`: Owner account that authorizes this call
- `--owner`: Owner public key
- `--agent`: Agent public key
- `--token`: Wrapped USDC or test token contract on Testnet
- `--daily_limit`: 1000000000 = 10 USDC with 8 decimals

**Expected Output:**
```
Invoking contract function...
 Wrapper contract invocation is not supported
Wrapper contract is precompiled

invoking Soroban contract from CLI on network testnet
Contract ID: CCBC...
Contract function: init
...
Transaction successful!
TX Hash: 1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
```

**📝 SAVE THIS:**
```
INIT_TX_HASH=1234567890abcdef...
OWNER=GCMR...
AGENT=GDAT...
MERCHANT=GMER...
TOKEN=CAQN...
```

---

## Step 4: Whitelist a Merchant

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
Transaction successful!
TX Hash: abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890
```

**📝 SAVE THIS:**
```
WHITELIST_TX_HASH=abcdef123456...
```

---

## Step 5: Fund Contract with Token

The contract needs tokens to pay out. First, find or deploy a token contract on Testnet:

**Option A: Use an existing Testnet token (USDC wrapper)**
```bash
# Token contract already exists on Testnet
TOKEN_CONTRACT="CBTQNVK..."  # Example USDC wrapper
```

**Option B: Deploy test token (if none exists)**
```bash
# Beyond scope of this guide - consult Stellar docs
# For testing: use an existing wrapped token
```

**Transfer tokens to contract:**
```bash
stellar contract invoke \
  --id CBTQNVK... \
  --source GCMR... \
  --network testnet \
  -- transfer \
  --from GCMR... \
  --to CCBC... \
  --amount 10000000000
```

**Expected Output:**
```
Transaction successful!
TX Hash: def1234567890abcdef1234567890abcdef1234567890abcdef1234567890ab
```

**📝 SAVE THIS:**
```
FUND_TX_HASH=def12345...
```

---

## Step 6: Successful Payment (Proof: Allowed Payout)

Agent pays merchant (within daily limit):

```bash
stellar contract invoke \
  --id CCBC... \
  --source GDAT... \
  --network testnet \
  -- pay \
  --merchant GMER... \
  --amount 500000000
```

**Expected Output:**
```
Transaction successful!
TX Hash: 567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234
Events:
  [paid] merchant=GMER..., amount=500000000, timestamp=1735516800
```

**📝 SAVE THIS (CRITICAL FOR PROOF):**
```
SUCCESS_PAY_TX_HASH=567890abcdef...
SUCCESS_PAY_AMOUNT=500000000
SUCCESS_PAY_TIMESTAMP=1735516800
```

**Verification:**
- Look up tx hash on: https://testnet.stellarexpert.com/
- Confirm transaction exists
- Confirm status: Successful

---

## Step 7: Rejected Payment (Proof: Policy Enforcement)

Agent tries to pay OVER the daily limit (this should FAIL):

```bash
stellar contract invoke \
  --id CCBC... \
  --source GDAT... \
  --network testnet \
  -- pay \
  --merchant GMER... \
  --amount 999999999
```

**Expected Output (FAILS as intended):**
```
Error: Invocation failed with error:
  Error: host contract error: ...
  Code: 4 (DailyLimitExceeded)
  
TX Hash: 890abcdef1234567890abcdef1234567890abcdef1234567890abcdef123456
```

**📝 SAVE THIS (CRITICAL FOR PROOF):**
```
REJECTED_PAY_TX_HASH=890abcdef1...
REJECTED_PAY_AMOUNT=999999999
REJECTED_ERROR_CODE=4
REJECTED_ERROR_NAME=DailyLimitExceeded
```

**Verification:**
- Look up tx hash on: https://testnet.stellarexpert.com/
- Confirm transaction exists (even though it failed)
- Confirm error: DailyLimitExceeded (proves policy enforcement works!)

---

## Proof Collection Summary

You should now have:

```
✅ CONTRACT_ID = CCBC... (deployed contract address)
✅ INIT_TX_HASH = 1234... (initialization successful)
✅ WHITELIST_TX_HASH = abcd... (merchant whitelisted)
✅ FUND_TX_HASH = def1... (contract funded)
✅ SUCCESS_PAY_TX_HASH = 5678... (payment succeeded)
✅ REJECTED_PAY_TX_HASH = 890a... (payment rejected - policy works!)
```

**All transactions verifiable on:** https://testnet.stellarexpert.com/

---

## Verification on Testnet Explorer

For each transaction hash, do this:

1. Go to: https://testnet.stellarexpert.com/
2. Paste transaction hash in search box
3. Verify:
   - ✅ Transaction appears
   - ✅ Status: Successful (or Failed for rejected payment)
   - ✅ Operation details match your command

**Example for SUCCESS_PAY_TX_HASH:**
```
Search: 567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234

Result:
  Status: ✅ Success
  Type: Invoke Soroban Contract
  Contract: CCBC...
  Operation: pay
  Amount: 500000000
  From: GDAT...
  To: CCBC...
  Timestamp: 2026-12-30 12:00:00 UTC
```

**Example for REJECTED_PAY_TX_HASH:**
```
Search: 890abcdef1234567890abcdef1234567890abcdef1234567890abcdef123456

Result:
  Status: ❌ Failed
  Error Code: 4 (DailyLimitExceeded)
  Type: Invoke Soroban Contract
  Contract: CCBC...
  Operation: pay
  Attempted Amount: 999999999
  Reason: Daily spending limit exceeded
```

---

## Update README.md with Live Proof

Once you have all transaction hashes, update README.md:

Replace the Testnet Artifacts section with:

```markdown
## Testnet Artifacts

**Live deployment on Stellar Testnet (Test SDF Network ; September 2015):**

| Item | Value |
|------|-------|
| **Network** | Testnet |
| **Contract ID** | `CCBC123DEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ` |
| **Owner Account** | `GCMR5J3IJVDCPJ2MFGHJKP77AAAAAAAAAAAAAAAAAAAAAAAAAAAAZQX5A` |
| **Agent Account** | `GDAT7QJ234567890ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLM` |
| **Merchant Account** | `GMER9XK234567890ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLM` |
| **Token Contract** | `CAQN5P234567890ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLM` |
| **Daily Limit** | 1,000,000,000 stroops (10 USDC, 8 decimals) |

**On-Chain Transactions (all verifiable on [Testnet Explorer](https://testnet.stellarexpert.com/)):**

| Event | Transaction Hash | Status | Proof |
|-------|------------------|--------|-------|
| **Contract Deploy** | `1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef` | ✅ Success | Contract created |
| **Init** | `1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef` | ✅ Success | Vault initialized with daily limit |
| **Whitelist Merchant** | `abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890` | ✅ Success | Merchant GMER... approved |
| **Fund Contract** | `def1234567890abcdef1234567890abcdef1234567890abcdef1234567890ab` | ✅ Success | 10 USDC transferred to contract |
| **Payment Success** | `567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234` | ✅ Success | Agent paid merchant 5 USDC |
| **Payment Rejected** | `890abcdef1234567890abcdef1234567890abcdef1234567890abcdef123456` | ❌ Failed | Over-limit payment blocked |

**Live Proof Summary:**
- ✅ **Merchant Whitelist Enforced**: Only whitelisted merchants can receive payments (attempted unapproved merchant would fail)
- ✅ **Daily Spending Cap Enforced**: Payment over daily limit (999,999,999 stroops) correctly rejected with `DailyLimitExceeded` error
- ✅ **On-Chain Authorization**: All transactions signed and verified on Testnet
- ✅ **Event Logging**: All operations emit events (verifiable in tx details)

**Judges Can Verify:**
1. Contract deployed: Search Contract ID on explorer
2. Transactions exist: Paste each tx hash on explorer
3. Successful payment: Verify "5 USDC" sent from contract to merchant
4. Rejected payment: Verify error code 4 (DailyLimitExceeded) for over-limit attempt
5. Policy enforcement: Confirm on-chain validation works as designed
```

---

## Update JUDGE_REFERENCE.md

Add this section to JUDGE_REFERENCE.md:

```markdown
## Live Testnet Proof

**Contract ID (Testnet):**
```
CCBC123DEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
```

**Verification Steps:**

1. **Contract Exists:**
   - Go to: https://testnet.stellarexpert.com/
   - Search: `CCBC123...`
   - Verify: Contract deployed, Soroban

2. **Payment Succeeded (Proof of Functionality):**
   - Search Tx Hash: `567890abcdef...`
   - Verify: Operation type = "invoke Soroban contract"
   - Verify: Operation name = "pay"
   - Verify: Amount = 500,000,000 stroops (5 USDC)

3. **Over-Limit Payment Rejected (Proof of Policy Enforcement):**
   - Search Tx Hash: `890abcdef...`
   - Verify: Status = Failed
   - Verify: Error Code = 4
   - Verify: Error Text = "DailyLimitExceeded"

**All transactions permanent on Testnet - judges can inspect at any time.**
```

---

## Commit to Git

Once README.md and JUDGE_REFERENCE.md are updated with real values:

```bash
# Stage updated docs
git add README.md JUDGE_REFERENCE.md

# Commit with meaningful message
git commit -m "docs: Add live Testnet deployment proof

- Contract ID: CCBC...
- Successful payment tx: 567890...
- Rejected payment tx: 890ab...

All transactions verifiable on Testnet explorer."

# Push to GitHub
git push origin main
```

---

## Final Checklist

Before considering submission complete:

- [ ] Contract deployed to Testnet
- [ ] Contract ID saved (CCBC...)
- [ ] Init transaction successful (hash saved)
- [ ] Merchant whitelisted (hash saved)
- [ ] Contract funded (hash saved)
- [ ] Successful payment verified (hash saved)
- [ ] Rejected payment verified (hash saved)
- [ ] All 6 tx hashes verified on Testnet explorer
- [ ] README.md updated with live artifacts
- [ ] JUDGE_REFERENCE.md updated with live artifacts
- [ ] Changes committed to git
- [ ] Code pushed to GitHub
- [ ] Ready for judge review

---

## Troubleshooting

### "Account not found"
```bash
# Account doesn't exist or not funded
# Go to https://friendbot.stellar.org/ and paste public key to fund
stellar account info GCMR...
# Should show: balance > 0 XLM
```

### "Contract not found after deploy"
```bash
# May take a few seconds to propagate
# Try again after 10 seconds
# Or check tx hash on explorer to confirm deployment
```

### "Merchant not allowed" on payment
```bash
# Merchant wasn't whitelisted
# Re-run set_merchant with --allowed true
# Verify whitelist transaction succeeded
```

### "Daily limit exceeded" on small payment
```bash
# Already spent some of daily limit
# Query remaining_allowance() to check
# Or wait for UTC day reset (timestamp / 86400)
```

### Transaction appears on explorer but not in CLI output
```bash
# Network latency - this is normal
# Always check explorer for confirmation
# Explorer is source of truth
```

---

## Example Real Output

Here's what actual success looks like:

```
$ ./deploy_testnet.sh
=== AgentGuard Testnet Deployment ===

[1/4] Checking Stellar CLI...
✓ stellar-cli 20.5.0

[2/4] Building contract with 'stellar contract build'...
✓ Contract built successfully

[3/4] Locating WASM binary...
✓ Found: agent_guard.wasm (145 KB)

[4/4] Deploying contract to Testnet...
✓ Contract deployed successfully

Deployment output:
Invoking contract...
Wrapper contract is precompiled
...

✓ Contract ID: CCBC123DEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
SAVE THIS CONTRACT ID!

$ stellar contract invoke --id CCBC... --source GCMR... --network testnet -- init ...
Transaction successful!
TX Hash: 1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef

$ stellar contract invoke --id CCBC... --source GCMR... --network testnet -- set_merchant --merchant GMER... --allowed true
Transaction successful!
TX Hash: abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890

$ stellar contract invoke --id CCBC... --source GDAT... --network testnet -- pay --merchant GMER... --amount 500000000
Transaction successful!
TX Hash: 567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234
Events:
  [paid] merchant=GMER..., amount=500000000

✅ Payment succeeded!

$ stellar contract invoke --id CCBC... --source GDAT... --network testnet -- pay --merchant GMER... --amount 999999999
Error: host contract error ...
Code: 4 (DailyLimitExceeded)
TX Hash: 890abcdef1234567890abcdef1234567890abcdef1234567890abcdef123456

✅ Over-limit correctly rejected!

👉 Now update README.md with real tx hashes and push to GitHub
```

---

**Follow this guide step-by-step to collect real Testnet proof.**

**All transactions will be permanent and verifiable - judges can check anytime.**

**After completing: Update README.md, commit, and you're ready to submit!**
