---
name: code-quality-guard
description: "Enforce automated code standards, static analysis (ShellCheck), formatting (shfmt), and test validation (BATS) across the project."
---

# Code Quality & Standards Guard

This skill defines the code quality, static analysis, formatting standards, and verification workflow for the codebase.

## 🛠️ Tooling Stack

1. **Static Analysis & Linting:** `shellcheck` (with `.shellcheckrc`)
2. **Code Formatting:** `shfmt -i 2 -ci -bn`
3. **Automated Unit Testing:** `bats tests/`
4. **Verification Script:** `./scripts/verify.sh` or `make verify`

---

## 📋 Code Verification Workflow

Always run the full verification suite before committing any changes:

```bash
# 1. Format code check
shfmt -d -i 2 -ci -bn dmde create.sh install.sh distrobox/lib/*.sh

# 2. ShellCheck linting
shellcheck --severity=warning \
  dmde create.sh install.sh \
  distrobox/lib/*.sh \
  distrobox/*/setup.sh \
  extras/*/*/install.sh \
  $(find extras -name 'uninstall.sh') \
  dotfiles/base.bashrc \
  dotfiles/*/env.sh \
  dotfiles/*/.bashrc

# 3. BATS Unit Test Suite
bats tests/
```

Or execute the all-in-one verification script:
```bash
./scripts/verify.sh
```

---

## 🛡️ Coding Standards & Conventions

### 1. Strict Error Handling
Every entrypoint and library script must start with strict bash flags:
```bash
set -euo pipefail
```

### 2. Variable Quoting & Expansion
- Always quote variables to prevent word splitting and globbing: `"$VAR"`, `"${ARRAY[@]}"`.
- Prefer `${VAR:-default}` for optional variables.
- Use `[[ ... ]]` instead of single `[ ... ]` for tests in Bash.

### 3. Modularity & Clean Functions
- Functions should follow `snake_case()` naming.
- Declare local variables with `local my_var="$1"`.
- Return non-zero status codes on failure (`return 1` or `die "message"`).

### 4. Idempotency
- Installation and configuration scripts must be idempotent (safe to run multiple times without duplicating entries in dotfiles or profile hooks).
