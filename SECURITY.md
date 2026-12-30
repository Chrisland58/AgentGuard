# AgentGuard Security & Best Practices

## Repository Security

### ✅ What's Safe to Commit
- Contract source code (`contracts/agent-guard/src/lib.rs`)
- Build configuration (`Cargo.toml`, `.cargo/config.toml`)
- Deployment scripts (`deploy_testnet.ps1`, `deploy_testnet.sh`)
- Demo scripts (`demo_flows.ps1`, `demo_flows.sh`)
- Documentation (all `.md` files)
- `.gitignore` and other config files

### ❌ Never Commit
- **Secret keys** (SK...)
- **Seed phrases** (12/24 words)
- **Private keys** in any form
- `.env` files with real values (use `.env.example` only)
- `deployment_info.json` with real accounts
- Personal account data

### .gitignore Coverage
```
.env                    # Never commit secrets
.env.local             # Local overrides
*.secret               # Any secret files
deployment_info.json   # Actual deployment metadata
deployment_info.env    # Actual deployment metadata
secrets/               # Secrets directory
```

---

## Script Security

### deploy_testnet.ps1 / deploy_testnet.sh

**✅ Secure Practices Implemented:**
- Uses environment variables for sensitive data (not command-line args)
- No hardcoded paths (uses relative paths from repo root)
- No hardcoded account addresses
- Validates input (checks public key format)
- Saves metadata locally (not leaked)
- Uses `stellar contract build` (official tool)

**Usage (Secure):**
```bash
# ✅ Secure: environment variable
export SOURCE_ACCOUNT="GCMR..." && ./deploy_testnet.sh

# ❌ Avoid: command-line argument visible in history
./deploy_testnet.sh "GCMR..."
```

**Key Handling:**
- Scripts use `--source <ACCOUNT>` flag
- Stellar CLI loads keys from `~/.config/stellar/keys/<PUBKEY>`
- Scripts never handle secret keys directly
- All key operations delegated to Stellar CLI

---

## Account Security

### Local Testnet Testing
- Create separate accounts for owner, agent, merchant
- Use **minimal XLM** (funds from friendbot only)
- Never use same key for multiple purposes
- Delete test keys after testing

### Key Storage
```bash
# Secure: Store in stellar config
~/.config/stellar/keys/<PUBKEY>  # Permissions: 600

# Insecure
~/.ssh/stellar_key               # Too permissive
./agent-key.txt                  # In repo (BAD)
env vars with STELLAR_SECRET_KEY # In shell history
```

### Environment Variables
```bash
# ✅ Secure
export SOURCE_ACCOUNT="GCMR..."              # Public key OK
export CONTRACT_ID="CCBC..."                 # Contract address OK

# ❌ Avoid
export STELLAR_SECRET_KEY="SK..."            # Never in env vars
export OWNER_SECRET="S..."                   # Never export secrets
source .env                                  # If .env has secrets
```

---

## Contract Security

### Authorization Boundaries
- ✅ Owner requires `require_auth()` for all policy changes
- ✅ Agent requires `require_auth()` for all payments
- ✅ Merchant whitelist prevents rogue payees
- ✅ Daily limit prevents overspending
- ✅ All state changes emit events (auditable)

### On-Chain Safety
- ✅ Invalid amounts rejected (must be > 0)
- ✅ Paused state prevents all payments
- ✅ Daily reset is deterministic (UTC day boundary)
- ✅ No unbounded loops or recursive calls
- ✅ No unsafe code in contract

### Limitations (Intentional)
- Single owner (no multi-sig) - documented limitation
- No fee mechanism - simplified scope
- Daily reset only (no hourly/minute limits) - simple design
- No cross-contract calls - contained scope

---

## Deployment Security

### Before Testnet Deployment
1. **Code Review**
   - [ ] Review `contracts/agent-guard/src/lib.rs` for logic
   - [ ] Verify auth boundaries
   - [ ] Check error handling
   - [ ] Confirm event logging

2. **Testing**
   - [ ] Run `cargo test --lib` (all 13 tests pass)
   - [ ] Verify no warnings in build output
   - [ ] Check WASM binary size (~145-150 KB)

3. **Configuration**
   - [ ] Never hardcode account addresses in scripts
   - [ ] Use environment variables for accounts
   - [ ] Verify .env.example has no secrets
   - [ ] Check .gitignore covers all sensitive files

### During Testnet Deployment
1. **Verify Accounts**
   - [ ] Owner account has enough XLM for gas
   - [ ] Agent account is funded
   - [ ] Merchant account exists
   - [ ] All accounts are on **Testnet only**

2. **Monitor Deployment**
   - [ ] Watch for errors in deployment output
   - [ ] Save contract ID immediately
   - [ ] Verify contract ID format (C...)
   - [ ] Record all transaction hashes

3. **Collect Proof**
   - [ ] Contract deployment tx hash
   - [ ] Init tx hash
   - [ ] Whitelist tx hash
   - [ ] Payment tx hash
   - [ ] Over-limit payment tx hash

### After Testnet Deployment
1. **Verification**
   - [ ] Check contract ID on Testnet explorer
   - [ ] Verify all transaction hashes on explorer
   - [ ] Confirm payment succeeded
   - [ ] Confirm over-limit payment failed

2. **Documentation**
   - [ ] Update README.md with real artifacts
   - [ ] Document any issues encountered
   - [ ] Save deployment_info.json (no secrets)
   - [ ] Remove any placeholder values

3. **Cleanup**
   - [ ] Delete test .env files
   - [ ] Remove local secret keys
   - [ ] Clear shell history (if needed)
   - [ ] Archive deployment_info.json safely

---

## Submission Security

### Repository Checklist
- [ ] No secret keys anywhere
- [ ] No .env with real values
- [ ] No hardcoded addresses
- [ ] All scripts work without hardcoded paths
- [ ] .gitignore properly configured
- [ ] Public repository accessible
- [ ] README has no secrets

### Submission Package
- [ ] README.md with live Testnet artifacts
- [ ] Contract ID (public - safe to share)
- [ ] Transaction hashes (public - safe to share)
- [ ] Owner/Agent/Merchant addresses (public - safe to share)
- [ ] No secret keys included
- [ ] No private account information

### Judge Verification
- [ ] Judges can build: `cargo test --lib`
- [ ] Judges can read: All documentation is clear
- [ ] Judges can verify: Tx hashes on Testnet explorer
- [ ] Judges cannot steal: No secrets in repo

---

## Common Security Mistakes

### ❌ Mistake: Committing Secrets
```bash
# BAD
echo "STELLAR_SECRET_KEY=SK..." >> .env
git add .env && git commit -m "add keys"
```

**Fix:**
```bash
# GOOD
cp .env.example .env
# Edit .env (never commit)
# .env is in .gitignore
```

### ❌ Mistake: Hardcoded Paths
```bash
# BAD
WASM_PATH="c:\Users\HomePC\Downloads\DRIPS PRPJECT\AgentGuard\..."
```

**Fix:**
```bash
# GOOD
WASM_FILE=$(find contracts -name "*.wasm" | head -1)
# Or use relative paths
WASM_FILE="contracts/agent-guard/target/.../agent_guard.wasm"
```

### ❌ Mistake: Command History Leaks
```bash
# BAD - visible in history
./deploy_testnet.sh "GCMR..." "SK..." 

# BAD - visible in history
stellar contract invoke --source SK...
```

**Fix:**
```bash
# GOOD - environment variable
export SOURCE_ACCOUNT="GCMR..."
./deploy_testnet.sh

# GOOD - Stellar CLI loads from secure location
stellar keys list  # Shows available keys
stellar contract invoke --source <KEY_NAME>
```

### ❌ Mistake: Shared Accounts
```bash
# BAD - same key for everything
export OWNER=G...
export AGENT=$OWNER      # Same!
export MERCHANT=$OWNER   # Same!
```

**Fix:**
```bash
# GOOD - separate accounts
export OWNER="GCMR..."
export AGENT="GDAT..."
export MERCHANT="GMER..."
```

---

## Safe Local Development

### Setup
```bash
# 1. Create separate test accounts
# (Use different keypairs than production)

# 2. Store keys securely
mkdir -p ~/.config/stellar/keys/
chmod 700 ~/.config/stellar/keys/
# Copy GCMR... secret key to ~/.config/stellar/keys/GCMR...
chmod 600 ~/.config/stellar/keys/GCMR...

# 3. Never commit keys
grep -r "SK\|^S" . --include="*.rs" --include="*.ps1" --include="*.sh" --include="*.md"
# Should show nothing
```

### Testing
```bash
# Run tests (no keys needed)
cargo test --lib

# Run locally against Testnet (keys needed from ~/.config)
export SOURCE_ACCOUNT="GCMR..."
./deploy_testnet.sh

# Never hardcode keys
export STELLAR_SECRET_KEY="SK..."  # Will leak in history!
```

### Cleanup
```bash
# After testing
history -c           # Clear shell history
unset SOURCE_ACCOUNT # Clear env vars
# Delete test keys if one-time use
rm ~/.config/stellar/keys/GCMR...
```

---

## Testnet vs Mainnet

### Testnet (Safe for Testing)
- ✅ Funds from friendbot (10,000 XLM)
- ✅ Resets every 3 months
- ✅ No real value
- ✅ Public explorer
- ✅ OK to leave transactions visible

### Mainnet (Never for Testing)
- ❌ Real XLM and other assets
- ❌ Transactions permanent
- ❌ Cost real money
- ❌ Public forever
- ❌ **Never use for development**

**Rule**: Always specify `--network testnet` in stellar CLI commands.

---

## Disaster Recovery

### If a Key is Compromised
1. **Immediately**: Create new account
2. **Within minutes**: Transfer funds to new account
3. **Report**: Report to Stellar community (if applicable)
4. **Rotate**: Update all references to new account

### If You Accidentally Commit Secrets
1. **Immediately**: Remove from repository
   ```bash
   git rm <secret-file>
   git commit --amend  # Only if not pushed
   ```
2. **Force push**: `git push -f` (only for private repos)
3. **Rotate**: New keys if public repo
4. **Git filter**: Remove from history (if critical)
   ```bash
   git filter-branch --tree-filter 'rm -f <secret-file>' HEAD
   ```

---

## Security Checklist

Before final submission:

**Code**
- [ ] No hardcoded secrets
- [ ] No hardcoded paths
- [ ] No hardcoded addresses
- [ ] All scripts use env vars
- [ ] .gitignore includes *.secret, .env, deployment_info.*

**Documentation**
- [ ] README has no secrets
- [ ] TESTNET_DEPLOYMENT.md has no secrets
- [ ] All examples use placeholders
- [ ] Instructions use environment variables

**Repository**
- [ ] Public repository
- [ ] No secret keys anywhere
- [ ] All scripts tested locally
- [ ] All documentation clear

**Submission**
- [ ] README updated with live Testnet artifacts
- [ ] Only public data included (IDs, addresses, tx hashes)
- [ ] No secrets in submission
- [ ] Judges can verify without risks

---

## Questions?

If you have security concerns:
1. Review this document
2. Check `.gitignore` coverage
3. Run: `git log --all -p | grep -i "secret\|private\|key"`
4. Consult Stellar security guidelines

---

**Last Updated:** December 30, 2026
**Applies to:** AgentGuard Testnet Deployment
