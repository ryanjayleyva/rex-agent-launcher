#!/usr/bin/env bash
# Install a coding agent from agents.conf on macOS, with Homebrew, curl, or npm.
#
# Usage: install-mac.sh <binary> --options        list "method|command" lines
#        install-mac.sh <binary> --method <name>  install with brew, curl, or npm
#
# <binary> is the first binary in agents.conf, such as claude or cursor-agent.
# Run it through install.sh, which picks the script for the OS. Exit statuses:
#   1  unknown agent, or a method this agent does not offer
#   2  the agent has no automated install
#
# The names below were checked against Homebrew, npm, and each vendor's
# installer on 2026-11-30. Don't guess Homebrew names: brew's "amp", "goose" and
# "copilot" are unrelated packages.

set -euo pipefail

# Print "brew package|curl installer url|npm package" for an agent, or fail when
# the agent is unknown. A Homebrew cask is written "cask:name". A part that is
# empty means the agent is not offered that way.
install_sources_for() {
  local binary=$1

  case $binary in
  aider) echo "aider|https://aider.chat/install.sh|" ;;
  amp) echo "|https://ampcode.com/install.sh|@sourcegraph/amp" ;;
  auggie) echo "||@augmentcode/auggie" ;;
  claude) echo "cask:claude-code|https://claude.ai/install.sh|" ;;
  cline) echo "cline||" ;;
  codebuddy) echo "|https://www.codebuddy.ai/cli/install.sh|@tencent-ai/codebuddy-code" ;;
  codex) echo "cask:codex|https://chatgpt.com/codex/install.sh|" ;;
  copilot) echo "cask:copilot-cli|https://gh.io/copilot-install|" ;;
  crush) echo "charmbracelet/tap/crush||@charmland/crush" ;;
  cursor-agent) echo "cask:cursor-cli|https://cursor.com/install|" ;;
  droid) echo "cask:droid|https://app.factory.ai/cli|" ;;
  gemini) echo "gemini-cli||@google/gemini-cli" ;;
  goose) echo "block-goose-cli|https://github.com/block/goose/releases/download/stable/download_cli.sh|" ;;
  kimi) echo "kimi-code|https://code.kimi.com/kimi-code/install.sh|" ;;
  kiro-cli) echo "cask:kiro-cli|https://cli.kiro.dev/install|" ;;
  opencode) echo "opencode|https://opencode.ai/install|" ;;
  pi) echo "pi-coding-agent|https://pi.dev/install.sh|" ;;
  qodercli) echo "|https://qoder.com/install|@qoder-ai/qodercli" ;;
  qwen) echo "qwen-code|https://qwen-code-assets.oss-cn-hangzhou.aliyuncs.com/installation/install-qwen-standalone.sh|" ;;
  vibe) echo "mistral-vibe|https://mistral.ai/vibe/install.sh|" ;;
  # Trae Agent is a git checkout built with uv, so there is nothing to run.
  trae-cli) echo "||" ;;
  *) return 1 ;;
  esac
}

# Print the usage text from the header comment above.
print_usage() {
  sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p;}' "$0"
}

# Print the command that installs the agent with a method, as shown to the user.
install_command_for() {
  local method=$1

  case $method in
  brew)
    if [[ $brew_package == cask:* ]]; then
      echo "brew install --cask ${brew_package#cask:}"
    else
      echo "brew install $brew_package"
    fi
    ;;
  curl) echo "curl -fsSL $curl_url | bash" ;;
  npm) echo "npm install -g $npm_package" ;;
  esac
}

# Run the install for one method.
run_install() {
  local method=$1
  local installer_script

  case $method in
  brew)
    if [[ $brew_package == cask:* ]]; then
      brew install --cask "${brew_package#cask:}"
    else
      brew install "$brew_package"
    fi
    ;;
  npm)
    npm install -g "$npm_package"
    ;;
  curl)
    # Download first, so a dropped connection can't run half a script.
    installer_script=$(mktemp -t install-agent)
    trap 'rm -f "$installer_script"' EXIT
    curl -fsSL "$curl_url" -o "$installer_script"
    bash "$installer_script"
    ;;
  esac
}

binary=${1:-}
action=${2:-}
chosen_method=${3:-}

if [[ -z $binary || ($action != --options && $action != --method) ]]; then
  print_usage
  exit 1
fi

if ! install_sources=$(install_sources_for "$binary"); then
  echo "install-mac.sh: unknown agent: $binary" >&2
  exit 1
fi
IFS='|' read -r brew_package curl_url npm_package <<<"$install_sources"

# The ways to install it here. Brew and npm only count when they are installed.
available_methods=()
[[ -n $brew_package ]] && command -v brew >/dev/null && available_methods+=(brew)
[[ -n $curl_url ]] && available_methods+=(curl)
[[ -n $npm_package ]] && command -v npm >/dev/null && available_methods+=(npm)

if ((${#available_methods[@]} == 0)); then
  echo "install-mac.sh: no automated install for $binary" >&2
  exit 2
fi

if [[ $action == --options ]]; then
  for method in "${available_methods[@]}"; do
    echo "$method|$(install_command_for "$method")"
  done
  exit 0
fi

if [[ " ${available_methods[*]} " != *" $chosen_method "* ]]; then
  echo "install-mac.sh: $binary cannot be installed with '$chosen_method' (try: ${available_methods[*]})" >&2
  exit 1
fi

if command -v "$binary" >/dev/null; then
  echo "$binary is already installed: $(command -v "$binary")"
  exit 0
fi

echo "==> $(install_command_for "$chosen_method")"
run_install "$chosen_method"

# Some installers only change PATH for new shells, so a miss is a hint, not an
# error.
if command -v "$binary" >/dev/null; then
  echo "==> $binary installed: $(command -v "$binary")"
else
  echo "==> Finished, but $binary is not on PATH yet. Open a new shell." >&2
fi
