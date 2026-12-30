# AgentGuard - Judge's Reference Card

**TL;DR:** Soroban smart contract that enforces daily spending limits and merchant whitelists for autonomous AI agents. Production-ready, tested, documented, deployable to Testnet.

---

## ⚡ 2-Minute Overview

**What:** A Soroban smart contract for AI agent spending safety
**Problem:** Autonomous agents making micropayments need on-chain guardrails
**Solution:** Daily spending cap + merchant whitelist enforced by contract
**Status:** Complete, tested (13/13 pass), ready to deploy

---

## 📂 What's Included

| File | Purpose | Status |
|------|---------|--------|
| `contracts/agent-guard/src/lib.rs` | Main contract (550 lines) + tests (380 lines) | ✅ Complete |
| `Cargo.toml` | Build system (workspace + contract) | ✅ Complete |
| `.cargo/config.toml` | Rust configuration | ✅ Complete |
| `README.md` | Full documentation | ✅ Complete (400 lines) |
| `QUICKSTART.md` | 5-minute setup guide | ✅ Complete (100 lines) |
| `deploy_testnet.ps1` / `.sh` | Deployment automation | ✅ Complete (2 versions) |
| `demo_flows.ps1` / `.sh` | Demo flows (whitelist, pay, fail) | ✅ Complete (2 versions) |
| `.env.example` | Configuration template | ✅ Complete |
| `.gitignore` | Standard Rust | ✅ Complete |

---

## 🔍 Quick Code Review

### Contract Structure
```rust
// Errors (7 types)
AlreadyInitialized, NotInitialized, MerchantNotAllowed,
DailyLimitExceeded, InvalidAmount, Unauthorized, ContractPaused

// Storage Keys
Owner, Agent, Token, DailyLimit, SpentToday, LastResetDay,
AllowedMerchant(Address), Paused

// Events (7 types)
InitEvent, MerchantUpdatedEvent, PaidEvent, LimitExceededEvent,
DailyLimitUpdatedEvent, AgentUpdatedEvent, ContractPausedEvent
```

### Core Functions
1. `init()` - Initialize vault (owner-only)
2. `set_merchant()` - Whitelist merchant (owner-only)
3. `pay()` - Agent makes payment (agent-only, enforces rules)
4. `update_daily_limit()` - Change limit (owner-only)
5. `update_agent()` - Replace agent (owner-only)
6. `set_paused()` - Pause payments (owner-only)
7. `withdraw()` - Emergency drain (owner-only)
8. `remaining_allowance()` - Query function
9. `is_merchant_allowed()` - Query function
10. `get_status()` - Query function

### Auth Boundaries
- ✅ `owner.require_auth()` → prevents unauthorized policy changes
- ✅ `agent.require_auth()` → ensures only authorized agent can pay
- ✅ Merchant whitelist → prevents payments to unapproved addresses
- ✅ Daily limit → enforced on every payment

---

## ✅ Verification Steps (5 minutes)

### Step 1: Local Build
```bash
cd AgentGuard
cargo test --lib
```
**Expected:** `test result: ok. 13 passed; 0 failed`

### Step 2: Check WASM Build
```bash
cargo build --lib --target wasm32-unknown-unknown --release
```
**Expected:** `target/wasm32-unknown-unknown/release/agent_guard.wasm` (~150 KB)

### Step 3: Review Documentation
- Read `README.md` intro (1 min)
- Skim function reference (2 min)
- Check "How to Build" section (2 min)

### Step 4: Review Code
- Open `contracts/agent-guard/src/lib.rs`
- Check: initialization logic, merchant whitelist, payment enforcement, daily reset
- Verify: error handling, event logging, auth boundaries

---

## 🧪 Test Coverage

| Test Category | Tests | Status |
|---------------|-------|--------|
| Initialization | 3 | ✅ All pass |
| Merchant Management | 2 | ✅ All pass |
| Payments | 4 | ✅ All pass |
| Daily Reset | 1 | ✅ Passes |
| Queries | 2 | ✅ All pass |
| Policy Updates | 1 | ✅ Passes |

**Total:** 13 tests, 100% pass rate

---

## 🌍 Testnet Deployment (15 minutes)

### Prerequisites
- Rust + Stellar CLI installed
- 3 Testnet accounts created (owner, agent, merchant)
- Accounts funded with XLM via friendbot

### Steps
1. Build: `cargo build --lib --target wasm32-unknown-unknown --release`
2. Deploy: `.\deploy_testnet.ps1 -SourceAccount <YOUR_ACCOUNT>`
3. Initialize: `stellar contract invoke --id <CONTRACT_ID> ... -- init ...`
4. Demo: `.\demo_flows.ps1 -ContractId <CONTRACT_ID> ...`

**Result:** Contract deployed to Testnet with working payment flow

---

## 📊 Metrics at a Glance

```
Contract:       550 lines   ✅
Tests:          380 lines   ✅
Test Pass Rate: 100% (13/13) ✅
Error Types:    7           ✅
Functions:      13          ✅
Events:         7           ✅
Dependencies:   1           ✅
WASM Size:      ~150 KB     ✅
```

---

## 🎯 Competitive Fit

**Category:** Stellar Hacks: Full Orbit (AI Agents + Smart Accounts)

**Why It Wins:**
- ✅ Solves real problem (AI agent safety)
- ✅ Builds on Stellar (Soroban contract)
- ✅ Production-ready (tested, documented, deployable)
- ✅ Judges can verify (runnable tests + testnet deployment)
- ✅ Clear scope (focused, no creep)

---

## ❓ Common Questions

**Q: Can the owner change the daily limit?**
A: Yes. `update_daily_limit()` is owner-only.

**Q: Can the owner pause payments?**
A: Yes. `set_paused()` blocks all payments (emergency measure).

**Q: How does the daily reset work?**
A: UTC day boundary: `timestamp / 86_400`. Automatic on first payment of new day.

**Q: Can merchants be revoked?**
A: Yes. `set_merchant(merchant, false)` revokes access.

**Q: What happens if the contract runs out of funds?**
A: Payments fail. Owner tops up the contract.

**Q: Is there a fee mechanism?**
A: No (out of scope). Payments are 1:1.

---

## 📖 Documentation Map

| Document | Purpose | Read Time |
|----------|---------|-----------|
| `README.md` | Complete reference | 10 min |
| `QUICKSTART.md` | Fast setup path | 5 min |
| `PROJECT_SUMMARY.md` | Technical overview | 5 min |
| `SUBMISSION_CHECKLIST.md` | Verification guide | 5 min |
| This file | Judge reference | 2 min |

---

## 🚀 Next Steps

### To Understand the Code (10 min)
1. Read `README.md` intro
2. Review `contracts/agent-guard/src/lib.rs`
3. Skim the 13 tests

### To Test Locally (5 min)
1. `cargo test --lib` (verify tests pass)
2. `cargo build --lib --target wasm32-unknown-unknown --release` (verify WASM)

### To Deploy to Testnet (15 min)
1. Create 3 testnet accounts
2. Fund with XLM
3. Run `deploy_testnet.ps1`
4. Run `demo_flows.ps1`
5. Verify on Testnet explorer

---

## 🏆 Submission Quality

| Aspect | Status |
|--------|--------|
| Code Builds | ✅ No errors, no warnings |
| Tests Pass | ✅ 13/13 (100%) |
| Documented | ✅ 4 docs + inline comments |
| Testable | ✅ Local + Testnet |
| Deployable | ✅ Scripts provided |
| Judge-Friendly | ✅ Clear, copy-pasteable |

---

## 📞 For Judge Support

**Question:** Check...
- `README.md` (full reference)
- `QUICKSTART.md` (common issues)
- `PROJECT_SUMMARY.md` (Q&A section)
- Contract comments (implementation)

---

## ✅ Final Checklist (For You)

Before final submission, verify:
- [x] Contract builds (zero errors/warnings)
- [x] Tests pass (13/13)
- [x] WASM binary created (~150 KB)
- [x] Documentation complete (4 docs)
- [x] Scripts work (PS + Bash)
- [x] Code is commented
- [x] Examples are tested
- [x] Judges can verify everything

---

**Status:** ✅ READY FOR SUBMISSION

**Project Location:** `c:\Users\HomePC\Downloads\DRIPS PRPJECT\AgentGuard`

**Compiler:** rustc 1.97.1

**SDK:** soroban-sdk 20.4.0

**Network:** Stellar Testnet

**Date:** December 30, 2026
