#!/usr/bin/env bash
# Install a coding agent from agents.conf on Linux, with Homebrew, curl, or npm.
#
# Usage: linux.sh <binary> --options        list "method|command" lines
#        linux.sh <binary> --method <name>  install with brew, curl, or npm
#
# <binary> is the first binary in agents.conf, such as claude or cursor-agent.
# Run it through install.sh, which picks the script for the OS. Exit statuses:
#   1  unknown agent, or a method this agent does not offer
#   2  the agent has no automated install
#
# Homebrew on Linux has formulae but no casks, so an agent that macOS installs
# with a cask is installed here with curl. The names below were checked against
# Homebrew, npm, and each vendor's installer on 2026-11-30. Don't guess Homebrew
# names: brew's "amp", "goose" and "copilot" are unrelated packages.

set -euo pipefail

# The name messages start with: the file name, as in the usage text above.
installer_name=linux.sh

# Print "brew formula|curl installer url|npm package" for an agent, or fail when
# the agent is unknown. A part that is empty means the agent is not offered that
# way.
install_sources_for() {
  local binary=$1

  case $binary in
  aider) echo "aider|https://aider.chat/install.sh|" ;;
  amp) echo "|https://ampcode.com/install.sh|@sourcegraph/amp" ;;
  auggie) echo "||@augmentcode/auggie" ;;
  claude) echo "|https://claude.ai/install.sh|" ;;
  cline) echo "cline||cline" ;;
  codebuddy) echo "|https://www.codebuddy.ai/cli/install.sh|@tencent-ai/codebuddy-code" ;;
  codex) echo "|https://chatgpt.com/codex/install.sh|" ;;
  copilot) echo "|https://gh.io/copilot-install|" ;;
  crush) echo "charmbracelet/tap/crush||@charmland/crush" ;;
  cursor-agent) echo "|https://cursor.com/install|" ;;
  droid) echo "|https://app.factory.ai/cli|" ;;
  gemini) echo "gemini-cli||@google/gemini-cli" ;;
  goose) echo "block-goose-cli|https://github.com/block/goose/releases/download/stable/download_cli.sh|" ;;
  kimi) echo "kimi-code|https://code.kimi.com/kimi-code/install.sh|" ;;
  kiro-cli) echo "|https://cli.kiro.dev/install|" ;;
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

# Print the path of a new temporary file for a downloaded installer. GNU mktemp
# needs the X's, and without them it fails on Linux.
make_temporary_file() {
  mktemp "${TMPDIR:-/tmp}/install-agent.XXXXXX"
}

# The rest of the installer is the same on every OS.
script_directory=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source-path=SCRIPTDIR source=core.sh
source "$script_directory/core.sh"

run_installer "$@"
