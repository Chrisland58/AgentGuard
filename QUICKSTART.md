# AgentGuard Quick Start

## 5-Minute Setup

### 1. Prerequisites
- Rust 1.70+ ([install](https://rustup.rs))
- Stellar CLI ([install](https://github.com/stellar/stellar-cli/releases))
- Testnet account funded with XLM ([friendbot](https://friendbot.stellar.org))

### 2. Build & Test (Local)
```bash
cd AgentGuard
cargo test --lib
```
Expected: **13 tests pass** ✅

### 3. Build WASM
```bash
cargo build --lib --target wasm32-unknown-unknown --release
```
Output: `target/wasm32-unknown-unknown/release/agent_guard.wasm` (~150 KB)

### 4. Deploy to Testnet
```bash
# Windows (PowerShell)
.\deploy_testnet.ps1 -SourceAccount "GCMR..." -NetworkPassphrase "Test SDF Network ; September 2015"

# macOS/Linux
export SOURCE_ACCOUNT="GCMR..." && ./deploy_testnet.sh
```

**Save the Contract ID** (e.g., `C...`)

### 5. Initialize
```bash
stellar contract invoke \
  --id <CONTRACT_ID> \
  --source <YOUR_PUBKEY> \
  --network testnet \
  -- init \
  --owner <YOUR_PUBKEY> \
  --agent <AGENT_PUBKEY> \
  --token <TOKEN_CONTRACT_ID> \
  --daily_limit 1000000000
```

### 6. Whitelist & Pay
```bash
# Whitelist merchant
stellar contract invoke \
  --id <CONTRACT_ID> \
  --source <YOUR_PUBKEY> \
  --network testnet \
  -- set_merchant \
  --merchant <MERCHANT_PUBKEY> \
  --allowed true

# Fund contract with token
stellar contract invoke \
  --id <TOKEN_CONTRACT_ID> \
  --source <YOUR_PUBKEY> \
  --network testnet \
  -- transfer \
  --from <YOUR_PUBKEY> \
  --to <CONTRACT_ADDRESS> \
  --amount 10000000000

# Agent pays
stellar contract invoke \
  --id <CONTRACT_ID> \
  --source <AGENT_PUBKEY> \
  --network testnet \
  -- pay \
  --merchant <MERCHANT_PUBKEY> \
  --amount 500000000
```

### 7. Run Full Demo
```bash
# Windows (PowerShell)
.\demo_flows.ps1 `
  -ContractId "<CONTRACT_ID>" `
  -OwnerAccount "<YOUR_PUBKEY>" `
  -AgentAccount "<AGENT_PUBKEY>" `
  -MerchantAccount "<MERCHANT_PUBKEY>" `
  -TokenContractId "<TOKEN_CONTRACT_ID>"

# macOS/Linux
export CONTRACT_ID="C..." OWNER_ACCOUNT="G..." AGENT_ACCOUNT="G..." \
  MERCHANT_ACCOUNT="G..." TOKEN_CONTRACT_ID="C..." && ./demo_flows.sh
```

---

## Key Files

| File | Purpose |
|------|---------|
| `contracts/agent-guard/src/lib.rs` | Soroban contract + unit tests |
| `deploy_testnet.ps1` / `deploy_testnet.sh` | Deployment automation |
| `demo_flows.ps1` / `demo_flows.sh` | Demo flows (whitelist, pay, fail) |
| `README.md` | Full documentation |
| `.env.example` | Configuration template |

---

## Common Issues

### "Stellar CLI not found"
Install from: https://github.com/stellar/stellar-cli/releases

### "Link error: link.exe not found"
Run only on WASM target:
```bash
cargo build --lib --target wasm32-unknown-unknown --release
```

### "Contract not initialized"
Make sure to run the `init` function first with your Owner account.

### "Merchant not allowed"
Whitelist merchant first with `set_merchant`.

---

## Next Steps

- **Explore contract code**: `contracts/agent-guard/src/lib.rs`
- **Read full docs**: See `README.md`
- **View events**: Check Testnet explorer for transaction hashes
- **Submit**: Include contract ID, tx hashes, and README in submission

---

**Ready? Start with `cargo test --lib` to verify your environment.**
