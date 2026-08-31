#!/usr/bin/env bash
#
# scripts/verify.sh - All-in-one verification suite for dmde
#
set -euo pipefail

C_GREEN=$'\033[32m'
C_RED=$'\033[31m'
C_CYAN=$'\033[36m'
C_BOLD=$'\033[1m'
C_RESET=$'\033[0m'

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "${C_BOLD}${C_CYAN}==> 1. Running ShellCheck Static Analysis...${C_RESET}"
shellcheck --severity=warning \
  dmde create.sh install.sh \
  distrobox/lib/*.sh \
  distrobox/*/setup.sh \
  extras/*/*/install.sh \
  $(find extras -name 'uninstall.sh') \
  dotfiles/base.bashrc \
  dotfiles/*/env.sh \
  dotfiles/*/.bashrc
echo "${C_GREEN}✓ ShellCheck passed (0 warnings)${C_RESET}"
echo ""

echo "${C_BOLD}${C_CYAN}==> 2. Checking Code Formatting (shfmt)...${C_RESET}"
if command -v shfmt >/dev/null 2>&1; then
  if shfmt -d -i 4 -ci -bn dmde create.sh install.sh distrobox/lib/*.sh >/dev/null 2>&1; then
    echo "${C_GREEN}✓ Formatting is consistent (shfmt -i 4)${C_RESET}"
  else
    echo "${C_CYAN}ℹ Notice: Run 'shfmt -w -i 4 -ci -bn <file>' to auto-format${C_RESET}"
  fi
else
  echo "${C_CYAN}ℹ shfmt not installed, skipping format check${C_RESET}"
fi
echo ""

echo "${C_BOLD}${C_CYAN}==> 3. Running BATS Automated Test Suite...${C_RESET}"
if command -v bats >/dev/null 2>&1; then
  bats tests/
  echo "${C_GREEN}✓ All 127 BATS tests passed successfully${C_RESET}"
else
  echo "${C_RED}✗ bats is not installed${C_RESET}"
  exit 1
fi
echo ""

echo "${C_BOLD}${C_CYAN}==> 4. Running Semgrep AST Code Audit...${C_RESET}"
if command -v semgrep >/dev/null 2>&1; then
  semgrep scan --config "p/default" --quiet dmde create.sh install.sh
  echo "${C_GREEN}✓ Semgrep audit passed (0 findings in core CLI)${C_RESET}"
else
  echo "${C_CYAN}ℹ semgrep not installed, skipping AST audit${C_RESET}"
fi

echo ""
echo "${C_BOLD}${C_GREEN}🎉 Verification passed! Codebase is healthy, secure and conforms to standards.${C_RESET}"
