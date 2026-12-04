#!/usr/bin/env bash
# Checks lib/login-path.sh against throwaway home directories: a PATH set only
# in ~/.zshrc, only in ~/.bashrc, or in a login file, plus the fallbacks.
# Runs on macOS and Linux. A shell that isn't installed is skipped, not failed.

set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
helper="$root/lib/login-path.sh"
failures=0

# Run the helper as shell $1 with a home holding the files in $2 (a directory).
run_helper() {
  local shell_path=$1 home=$2
  env -i HOME="$home" ZDOTDIR="$home" SHELL="$shell_path" PATH="/usr/bin:/bin" \
    sh "$helper"
}

check() {
  local name=$1 want=$2 got=$3
  if [[ $got == *"$want"* ]]; then
    echo "ok   $name"
  else
    echo "FAIL $name: wanted '$want' in '$got'"
    failures=$((failures + 1))
  fi
}

# Pass when $3 does not contain $2.
check_absent() {
  local name=$1 unwanted=$2 got=$3
  if [[ $got == *"$unwanted"* ]]; then
    echo "FAIL $name: found '$unwanted' in '$got'"
    failures=$((failures + 1))
  else
    echo "ok   $name"
  fi
}

check_empty() {
  local name=$1 got=$2
  if [[ -z $got ]]; then
    echo "ok   $name"
  else
    echo "FAIL $name: wanted nothing, got '$got'"
    failures=$((failures + 1))
  fi
}

new_home() { mktemp -d "${TMPDIR:-/tmp}/rex-login-path.XXXXXX"; }

zsh_path=$(command -v zsh || true)
bash_path=$(command -v bash || true)

if [[ -n $zsh_path ]]; then
  home=$(new_home)
  cat >"$home/.zshrc" <<'RC'
echo noise
export PATH="/fake/zshrc-bin:$PATH"
RC
  got=$(run_helper "$zsh_path" "$home")
  check "zsh: PATH set only in ~/.zshrc" "/fake/zshrc-bin" "$got"
  check_absent "zsh: startup output ignored" "noise" "$got"
  rm -rf "$home"

  home=$(new_home)
  cat >"$home/.zprofile" <<'RC'
export PATH="/fake/zprofile-bin:$PATH"
RC
  check "zsh: PATH set in ~/.zprofile" "/fake/zprofile-bin" "$(run_helper "$zsh_path" "$home")"
  rm -rf "$home"
else
  echo "skip zsh tests: zsh not installed"
fi

if [[ -n $bash_path ]]; then
  home=$(new_home)
  cat >"$home/.bashrc" <<'RC'
echo noise
export PATH="/fake/bashrc-bin:$PATH"
RC
  got=$(run_helper "$bash_path" "$home")
  check "bash: PATH set only in ~/.bashrc" "/fake/bashrc-bin" "$got"
  check_absent "bash: startup output ignored" "noise" "$got"
  rm -rf "$home"

  home=$(new_home)
  cat >"$home/.profile" <<'RC'
export PATH="/fake/profile-bin:$PATH"
RC
  check "bash: PATH set in ~/.profile" "/fake/profile-bin" "$(run_helper "$bash_path" "$home")"
  rm -rf "$home"
else
  echo "skip bash tests: bash not installed"
fi

# Fallbacks: nothing usable means nothing is printed, and the exit status is 0.
home=$(new_home)
got=$(run_helper "/nonexistent/shell" "$home")
status=$?
if [[ -n $zsh_path ]]; then
  # SHELL is unusable, so it falls back to zsh, which has no rc files here.
  check "unusable SHELL falls back to zsh" "/usr/bin" "$got"
else
  check_empty "unusable SHELL, no zsh: prints nothing" "$got"
fi
check "unusable SHELL exits 0" "0" "$status"

# A real executable that fails, so the helper uses it instead of falling back.
printf '#!/bin/sh\nexit 1\n' >"$home/failing-shell"
chmod +x "$home/failing-shell"
got=$(env -i HOME="$home" PATH="/usr/bin:/bin" SHELL="$home/failing-shell" sh "$helper")
check_empty "shell that fails prints nothing" "$got"
rm -rf "$home"

if ((failures)); then
  echo "$failures check(s) failed"
  exit 1
fi
echo "all checks passed"
