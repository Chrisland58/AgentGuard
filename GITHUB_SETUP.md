# AgentGuard GitHub Setup & Submission

## Why GitHub?

For Stellar Hacks: Full Orbit, your code needs to be:
1. **Publicly accessible** - judges can clone it
2. **Verifiable** - judges can build & test it
3. **Reproducible** - exact commit judges see
4. **Auditable** - no changes to submission after deadline

GitHub satisfies all these requirements.

---

## Repository Setup

### 1. Create GitHub Repository

1. Go to: https://github.com/new
2. **Repository name**: `agent-guard`
3. **Description**: "Policy-enforced smart account vault for AI agents on Stellar"
4. **Public**: ✅ (must be public for judges)
5. **Initialize with**: None (we'll push existing code)
6. Click "Create repository"

**You'll get:**
```
https://github.com/<USERNAME>/agent-guard
```

### 2. Initialize Git Locally

From the AgentGuard directory:

```bash
cd "c:\Users\HomePC\Downloads\DRIPS PRPJECT\AgentGuard"

# Initialize git (if not already)
git init

# Check git status
git status
```

### 3. Add Remote

```bash
# Add GitHub as remote
git remote add origin https://github.com/<USERNAME>/agent-guard.git

# Verify
git remote -v
# Should show:
# origin  https://github.com/<USERNAME>/agent-guard.git (fetch)
# origin  https://github.com/<USERNAME>/agent-guard.git (push)
```

### 4. Configure Git

```bash
# Set your name and email (for commit attribution)
git config user.name "Your Name"
git config user.email "your.email@example.com"

# Or globally (all repos)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### 5. Add Files

```bash
# Stage all files
git add .

# Verify what will be committed
git status

# Should show:
# new file:   .cargo/config.toml
# new file:   .env.example
# new file:   .gitignore
# new file:   Cargo.toml
# ... etc
```

### 6. Create Initial Commit

```bash
git commit -m "Initial commit: AgentGuard Soroban contract with deployment scripts"

# Example detailed message:
git commit -m "
feat: AgentGuard - policy-enforced spending vault for AI agents

- Soroban smart contract with 13 unit tests (all passing)
- Owner-controlled merchant whitelist and daily spending limits
- Deployment and demo scripts for Stellar Testnet
- Comprehensive documentation and security guidelines

Features:
- init() - Owner initializes vault with daily limit and authorized agent
- set_merchant() - Owner whitelists/revokes merchants
- pay() - Agent makes payments (enforced: auth, merchant whitelist, daily limit)
- update_daily_limit(), update_agent(), set_paused() - Owner policy management
- withdraw() - Owner emergency drain
- Queries: remaining_allowance(), is_merchant_allowed(), get_status()

Testing:
- 13 unit tests covering all critical paths
- 100% pass rate
- Comprehensive error handling
- Full event logging

For Stellar Hacks: Full Orbit competition
"
```

### 7. Push to GitHub

```bash
# Push initial commit
git branch -M main
git push -u origin main

# Verify on GitHub
# https://github.com/<USERNAME>/agent-guard
```

---

## Repository Contents Verification

After pushing, verify on GitHub:

✅ **Files Present**
```
.cargo/config.toml
.env.example
.gitignore
Cargo.toml
Cargo.lock
build.sh
contracts/
  agent-guard/
    Cargo.toml
    src/
      lib.rs
demo_flows.ps1
demo_flows.sh
deploy_testnet.ps1
deploy_testnet.sh
FILES_SUMMARY.txt
GITHUB_SETUP.md
JUDGE_REFERENCE.md
PROJECT_SUMMARY.md
QUICKSTART.md
README.md
SECURITY.md
SUBMISSION_CHECKLIST.md
TESTNET_DEPLOYMENT.md
```

✅ **GitHub Features Visible**
- README.md displayed on main page
- Commits listed in commit history
- Branch: `main`
- Code tab shows file structure
- No secrets visible

---

## Pre-Testnet Deployment Checks

Before deploying to Testnet and updating README:

```bash
# 1. Verify no secrets in repo
git log --all -p | grep -i "secret\|STELLAR_SECRET\|SK"
# Should show nothing

# 2. Verify no hardcoded paths
grep -r "c:\\Users\|/Users\|/home" contracts/ scripts/ *.md
# Should show nothing

# 3. Verify .gitignore works
git check-ignore -v .env
git check-ignore -v deployment_info.json
# Should show that files are ignored

# 4. Test build locally
cargo test --lib
# All tests pass

# 5. Review README.md
# No secrets visible
# Examples use placeholders (GCMR..., CCBC..., etc.)
```

---

## After Testnet Deployment

### 1. Update README.md with Live Artifacts

```markdown
## Testnet Artifacts

**Live deployment on Stellar Testnet:**

| Item | Value |
|------|-------|
| **Network** | Testnet (Test SDF Network ; September 2015) |
| **Contract ID** | `CCBCDE...` |
| **Owner Account** | `GCMR5J3...` |
| **Agent Account** | `GDAT7QJ...` |
| **Merchant Account** | `GMER9XK...` |
| **Token Contract** | `CBTQNVK...` (USDC equivalent) |
| **Daily Limit** | 1,000,000,000 stroops (10 USDC, 8 decimals) |

**Transactions:**

| Event | Tx Hash | Status |
|-------|---------|--------|
| Contract Deploy | `...` | ✅ Successful |
| Init | `...` | ✅ Successful |
| Set Merchant | `...` | ✅ Successful |
| Pay (Success) | `...` | ✅ Successful (amount: 500,000,000) |
| Pay (Over Limit) | `...` | ❌ Rejected (DailyLimitExceeded) |

**Verification:** All transactions verifiable on [Stellar Testnet Explorer](https://testnet.stellarexpert.com/)
```

### 2. Commit Updated README

```bash
git add README.md
git commit -m "docs: Add live Testnet deployment artifacts

- Contract ID: CCBCDE...
- Owner, Agent, Merchant addresses
- Transaction hashes from successful demo flows
- Links to Testnet explorer for verification
"

git push origin main
```

### 3. Create GitHub Release (Optional)

For final submission, create a release:

1. Go to: `https://github.com/<USERNAME>/agent-guard/releases`
2. Click "Create a new release"
3. **Tag version**: `v1.0.0` or `testnet-v1`
4. **Release title**: "AgentGuard v1.0 - Stellar Hacks Submission"
5. **Description**:
   ```
   AgentGuard - Policy-Enforced Smart Account Vault for AI Agents

   ## Key Details
   - Smart Contract: Soroban (Rust) with 13 unit tests (100% pass)
   - Network: Stellar Testnet
   - Contract ID: CCBCDE...
   - Status: Deployed and tested

   ## Live Proof
   - Init tx: ...
   - Payment tx: ...
   - Demo flows: See README.md

   See README.md for full documentation and deployment guide.
   ```
6. Click "Publish release"

---

## Submission to Stellar Hacks

### Provide These Details

1. **GitHub Repository URL**
   ```
   https://github.com/<USERNAME>/agent-guard
   ```

2. **Main Branch**
   ```
   main
   ```

3. **Submission Commit Hash**
   ```
   git log -1 --oneline
   # Shows the exact commit judges will review
   ```

4. **Contract ID**
   ```
   CCBCDE...
   ```

5. **README Location**
   ```
   https://github.com/<USERNAME>/agent-guard/blob/main/README.md
   ```

### Submission Checklist

- [ ] Repository is public
- [ ] README.md visible on main page
- [ ] Code builds: `cargo test --lib` passes
- [ ] No secrets anywhere
- [ ] All files present
- [ ] Deployment scripts are correct
- [ ] Live Testnet artifacts in README
- [ ] TESTNET_DEPLOYMENT.md explains real deployment
- [ ] SECURITY.md documents best practices
- [ ] Commit message is clear

---

## Judge's Verification Workflow

**What judges will do:**

1. **Clone repository**
   ```bash
   git clone https://github.com/<USERNAME>/agent-guard
   cd agent-guard
   ```

2. **Review README.md**
   - Problem statement ✓
   - Architecture ✓
   - Live artifacts ✓
   - Setup instructions ✓

3. **Build and test**
   ```bash
   cargo test --lib
   # Expects: test result: ok. 13 passed; 0 failed
   ```

4. **Review code**
   - `contracts/agent-guard/src/lib.rs` (550 lines contract + 380 lines tests)
   - Verify logic, error handling, auth boundaries

5. **Verify on Testnet**
   - Look up Contract ID on https://testnet.stellarexpert.com/
   - Check transaction hashes
   - Confirm payments and rejections

6. **Score**
   - Code quality ✓
   - Testing ✓
   - Documentation ✓
   - Live proof ✓
   - Submission quality ✓

---

## Common Issues & Fixes

### Issue: "Repository not found"
```bash
# Verify remote
git remote -v

# If wrong remote
git remote remove origin
git remote add origin https://github.com/<USERNAME>/agent-guard.git
```

### Issue: "Permission denied (publickey)"
```bash
# Setup SSH key (if not done)
ssh-keygen -t ed25519 -C "your_email@example.com"
# Add public key to GitHub: Settings > SSH and GPG keys

# Or use HTTPS with token
git remote set-url origin https://<TOKEN>@github.com/<USERNAME>/agent-guard.git
```

### Issue: "Main branch doesn't exist"
```bash
# Create main branch
git checkout -b main
git push -u origin main
```

### Issue: Secrets Were Accidentally Committed
```bash
# Remove from history (dangerous - use with caution)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch .env deployment_info.json" \
  --prune-empty --tag-name-filter cat -- --all

# Force push (overwrites history)
git push -f origin main

# Notify judges if applicable
```

---

## Final Checklist

Before final submission:

**GitHub Setup**
- [ ] Repository created and public
- [ ] All code committed
- [ ] No secrets in git history
- [ ] Main branch is default

**Code Quality**
- [ ] README.md is comprehensive
- [ ] All tests pass locally
- [ ] WASM builds successfully
- [ ] No compiler warnings

**Live Proof**
- [ ] Contract deployed to Testnet
- [ ] Artifacts updated in README
- [ ] Transaction hashes verified
- [ ] Deployment scripts work

**Documentation**
- [ ] README has live artifacts
- [ ] TESTNET_DEPLOYMENT.md is complete
- [ ] SECURITY.md explains best practices
- [ ] All placeholders filled with real values

**Submission**
- [ ] GitHub URL provided
- [ ] Commit hash documented
- [ ] Contract ID provided
- [ ] Ready for judge review

---

## Example GitHub Repository

**What judges will see:**

```
agent-guard/
├── README.md                    ← Judges start here
├── QUICKSTART.md
├── TESTNET_DEPLOYMENT.md
├── SECURITY.md
├── Cargo.toml
├── Cargo.lock
├── contracts/
│   └── agent-guard/
│       ├── Cargo.toml
│       └── src/lib.rs          ← Judges review this
├── deploy_testnet.ps1          ← Judges see this
├── deploy_testnet.sh           ← Judges see this
├── demo_flows.ps1              ← Judges see this
├── demo_flows.sh               ← Judges see this
└── .gitignore                  ← Judges verify this
```

---

**Ready to submit? Create that GitHub repository!**

---

**Last Updated:** December 30, 2026
**For:** Stellar Hacks: Full Orbit Submission
