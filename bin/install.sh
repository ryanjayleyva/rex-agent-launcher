#!/usr/bin/env bash
# Install a coding agent from agents.conf, using the installer for this OS.
#
# Usage: install.sh <binary> --options        list the ways to install it here
#        install.sh <binary> --method <name>  install it with one of them
#
# <binary> is the first binary in agents.conf, such as claude or cursor-agent.
# --options prints one "method|command" line per way, such as
# "curl|curl -fsSL https://claude.ai/install.sh | bash". The methods are brew,
# curl, and npm, and which ones appear depends on the OS and on what is
# installed.
#
# This script only picks the installer: install-mac.sh, install-linux.sh, or
# install-windows.sh, next to this file. Exit statuses:
#   1  unknown agent (from the installer)
#   2  the agent has no automated install here (from the installer)
#   3  this OS has no installer yet, so the caller should open the docs page

set -euo pipefail

# Print the name used in the installer's file name for this OS, or fail when the
# OS is not supported.
detect_os() {
  case "$(uname -s)" in
  Darwin) echo mac ;;
  Linux) echo linux ;;
  MINGW* | MSYS* | CYGWIN*) echo windows ;;
  *) return 1 ;;
  esac
}

if ! operating_system=$(detect_os); then
  echo "install.sh: unsupported OS: $(uname -s)" >&2
  exit 3
fi

script_directory=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
installer=$script_directory/install-$operating_system.sh

if [[ ! -x $installer ]]; then
  echo "install.sh: no installer for $operating_system yet" >&2
  exit 3
fi

exec "$installer" "$@"
