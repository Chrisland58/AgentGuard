# Testnet Artifacts - Template for Real Submission

**This file shows what your README.md Testnet Artifacts section should look like after real deployment.**

---

## Example 1: Filled with Real Values (Do This!)

```markdown
## Testnet Artifacts

**Live Deployment Evidence** (Stellar Testnet - Test SDF Network)

| Item | Value | Notes |
|------|-------|-------|
| **Network** | Testnet | Test SDF Network ; September 2015 |
| **Contract ID** | `CCBC26ZQNQRQVH7LZKTARSJP6FMWYHHQX6TZXH7YQNXMQK3VGZGF2YJT` | Deployed via `stellar contract deploy` |
| **Owner Account** | `GCMR5J3IJVDCPJ2MFGHJKP77UJHYQ7TQPZPW2UJXLPFCVL7CJZVB2YRJ` | Controls vault, sets policies |
| **Agent Account** | `GDAT7QJ2JMRWXCPKTSGQXC6C7GHCWRSW5LJYVFKPWW42Q2WXJL3TQFK` | Makes payments autonomously |
| **Merchant Account** | `GMER9XKLMN3PQRST2UVWXYZ4ABCDEFGH5IJKLMNOPQRSTUVWXYZ6ABCD` | Receives payments |
| **Token Contract** | `CAQN5PECXUAHNABFGJIJP3VJLMKMNOPQRSTUVWXYZABCDEFGHIJKLMNO` | USDC wrapper (8 decimals) |
| **Daily Limit** | 1,000,000,000 stroops | 10 USDC with 8 decimal places |

### On-Chain Transaction Proof

**All transactions verified on [Stellar Testnet Expert](https://testnet.stellarexpert.com/)**

| Event | Transaction Hash | Status | What It Proves |
|-------|------------------|--------|-------|
| **Contract Deployment** | `1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef` | ✅ Success | Contract live on Testnet |
| **Vault Initialization** | `aaaaaabbbbbbccccccddddddeeeeeeffffffffgggggghhhhhhjjjjjjkkkkkk` | ✅ Success | Owner set, agent authorized, daily limit 10 USDC |
| **Whitelist Merchant** | `llllllmmmmmmnnnnnnooooooooooooppppppqqqqqrrrrrrssssssstttttttt` | ✅ Success | Merchant GMER... approved for payments |
| **Fund Contract** | `uuuuuuvvvvvvwwwwwwxxxxxxxxyyyyyyyyzzzzzz11111112222222333333333` | ✅ Success | 100 USDC transferred to contract wallet |
| **Successful Payment** | `44444445555555666666777777888888999999aaaabbbbbbccccccddddddeeee` | ✅ Success | Agent paid merchant 5 USDC; event logged |
| **Over-Limit Rejected** | `ffffgggggghhhhhhiiiiiijjjjjjkkkkkkllllllmmmmmmnnnnnnoooooopppppp` | ❌ Failed | Payment exceeding daily cap correctly rejected |

### Live Proof Summary

✅ **Merchant Whitelist Enforced**
- Only whitelisted merchant can receive payments
- Attempting payment to non-whitelisted address would fail
- Tx hash proves merchant authorization works on-chain

✅ **Daily Spending Cap Enforced**
- Successfully paid 5 USDC (within 10 USDC daily limit)
- Attempted 999 USDC payment correctly rejected
- Error code 4 (DailyLimitExceeded) confirms policy is enforced
- Tx hash proves on-chain validation works

✅ **Owner Authorization Required**
- Owner initialized vault with specific policies
- Only owner can whitelist merchants or change daily limit
- require_auth() enforced at contract level

✅ **Agent Authorization Required**
- Only agent (GDAT...) can execute payments
- Agent key compromise limited by daily cap and merchant whitelist
- Autonomous payments with on-chain safety guardrails

✅ **On-Chain Event Logging**
- All transactions generate events
- Events include merchant, amount, timestamp
- Fully auditable on-chain (not off-chain simulation)

### Verification Instructions for Judges

**1. Verify Contract Exists:**
```
Go to: https://testnet.stellarexpert.com/
Search: CCBC26ZQNQRQVH7LZKTARSJP6FMWYHHQX6TZXH7YQNXMQK3VGZGF2YJT
Verify: Contract type = Soroban, Status = OK
```

**2. Verify Successful Payment:**
```
Search: 44444445555555666666777777888888999999aaaabbbbbbccccccddddddeeee
Verify: Operation = "invoke Soroban contract"
Verify: Function = "pay"
Verify: Amount = 500000000 stroops (5 USDC)
Verify: Merchant = GMER9XKLMN3PQRST2UVWXYZ4ABCDEFGH5IJKLMNOPQRSTUVWXYZ6ABCD
```

**3. Verify Over-Limit Rejection:**
```
Search: ffffgggggghhhhhhiiiiiijjjjjjkkkkkkllllllmmmmmmnnnnnnoooooopppppp
Verify: Operation = "invoke Soroban contract"
Verify: Status = Failed
Verify: Error Code = 4 (DailyLimitExceeded)
Verify: This proves policy enforcement works!
```

---

## Example 2: What NOT to Submit (Placeholders)

❌ **DON'T DO THIS:**

```markdown
## Testnet Artifacts

| Item | Value |
|------|-------|
| **Contract ID** | `C...` |
| **Owner Account** | `G...` |
| **Tx: Payment** | `<hash>` |
| **Tx: Over-Limit** | `<hash>` |
```

**Problem:** Judges see only placeholders, not real proof
- Can't verify contract exists
- Can't check transaction hashes
- No evidence contract actually works
- Looks like unfinished submission

---

## How to Get Real Values

**Follow TESTNET_PROOF.md:**

1. **Build** (`stellar contract build`)
2. **Deploy** (`stellar contract deploy`)
3. **Initialize** (`stellar contract invoke -- init`)
4. **Whitelist merchant** (`stellar contract invoke -- set_merchant`)
5. **Fund contract** (transfer tokens)
6. **Successful payment** (`stellar contract invoke -- pay` with small amount)
7. **Rejected payment** (`stellar contract invoke -- pay` with over-limit amount)
8. **Collect hashes** from CLI output or Testnet explorer
9. **Update README.md** with real values
10. **Commit & push** to GitHub

---

## Real Transaction Hash Format

**What a real Stellar Testnet transaction hash looks like:**

```
Transaction Hash: 1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
```

**Length:** Exactly 64 hex characters (256 bits)
**Format:** Lowercase hex (a-f, 0-9)
**Where to find:** 
- CLI output from `stellar contract invoke`
- Testnet explorer at https://testnet.stellarexpert.com/

---

## Real Contract ID Format

**What a real Soroban contract ID looks like:**

```
Contract ID: CCBC26ZQNQRQVH7LZKTARSJP6FMWYHHQX6TZXH7YQNXMQK3VGZGF2YJT
```

**Length:** 56 characters
**Format:** Uppercase alphanumeric
**Starts with:** `C` (indicates Stellar contract)
**Where to find:** 
- CLI output from `stellar contract deploy`
- Or query any deployed contract

---

## Expected Timeline

**To get real proof:**

```
Build contract:        5 minutes
Deploy to Testnet:     3 minutes
Initialize:            2 minutes
Whitelist merchant:    1 minute
Fund contract:         2 minutes
Successful payment:    1 minute
Rejected payment:      1 minute
Verify on explorer:    3 minutes
Update README:         5 minutes
Commit & push:         1 minute
─────────────────────────────
Total:                ~25 minutes
```

---

## Final Check Before Submitting

✅ **Contract ID** is real (search on Testnet explorer, it exists)
✅ **Transaction hashes** are real (all 64 hex characters)
✅ **Status** column shows ✅ Success or ❌ Failed (actual outcomes)
✅ **At least 1 ✅ payment** proves it works
✅ **At least 1 ❌ rejection** proves policy enforcement works
✅ **All hashes verifiable** on https://testnet.stellarexpert.com/
✅ **NO placeholders** like C..., G..., or <hash>
✅ **NO made-up values** (each hash must be real, traceable)

---

## Why Real Proof Matters

| What | With Real Proof | With Placeholders |
|-----|-----------------|-------------------|
| **Contract exists?** | ✅ Verifiable on explorer | ❌ Unknown |
| **Code actually deploys?** | ✅ See contract on-chain | ❌ Not proven |
| **Policy enforcement works?** | ✅ See rejected payment | ❌ Just claims |
| **Judge confidence** | ✅ High | ❌ Very low |
| **Submission quality** | ✅ Professional | ❌ Incomplete |
| **Score** | ✅ Full points | ❌ Severely penalized |

---

## Copy-Paste Template

Here's the markdown you should copy and fill in:

```markdown
## Testnet Artifacts

**Live Deployment on Stellar Testnet:**

| Item | Value |
|------|-------|
| **Contract ID** | `<PASTE_REAL_CONTRACT_ID>` |
| **Owner Account** | `<PASTE_REAL_OWNER_PUBLIC_KEY>` |
| **Agent Account** | `<PASTE_REAL_AGENT_PUBLIC_KEY>` |
| **Merchant Account** | `<PASTE_REAL_MERCHANT_PUBLIC_KEY>` |
| **Token Contract** | `<PASTE_REAL_TOKEN_CONTRACT_ID>` |
| **Daily Limit** | 1,000,000,000 stroops (10 USDC, 8 decimals) |

**Transactions (all verifiable on [Testnet Explorer](https://testnet.stellarexpert.com/)):**

| Event | Tx Hash | Status |
|-------|---------|--------|
| Deploy | `<PASTE_DEPLOY_TX_HASH>` | ✅ Success |
| Init | `<PASTE_INIT_TX_HASH>` | ✅ Success |
| Whitelist | `<PASTE_WHITELIST_TX_HASH>` | ✅ Success |
| Fund | `<PASTE_FUND_TX_HASH>` | ✅ Success |
| Payment (Success) | `<PASTE_SUCCESS_PAYMENT_TX_HASH>` | ✅ Success |
| Payment (Rejected) | `<PASTE_REJECTED_PAYMENT_TX_HASH>` | ❌ Failed (DailyLimitExceeded) |

**Proof of Functionality:**
- ✅ Contract deployed and queryable
- ✅ Payment succeeds for whitelisted merchant within daily limit
- ✅ Payment fails for over-limit amount (policy enforced)
- All transactions permanent on Testnet - judges can verify any time.
```

---

**Next Step:** Follow TESTNET_PROOF.md to collect real values, then fill this in!
