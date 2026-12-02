#!/bin/sh
# Print the PATH the user's own shell would have, so the picker can find agents
# that are put on PATH in ~/.zshrc or ~/.bashrc, which a login zsh doesn't read.
#
# It asks $SHELL (falling back to zsh) to run as an interactive login shell, and
# reads PATH between markers so anything the startup files print is ignored.
# Prints nothing when the shell can't be run or gives no PATH; the caller keeps
# its own PATH then.
#
# bash reads only ~/.bash_profile or ~/.profile as a login shell, and ~/.bashrc
# only when those source it, so ~/.bashrc is sourced here as well.

shell=${SHELL:-}
case $shell in
/*) [ -x "$shell" ] || shell= ;;
*) shell= ;;
esac
if [ -z "$shell" ]; then
  shell=$(command -v zsh) || exit 0
fi

before=
case ${shell##*/} in
bash)
  # shellcheck disable=SC2016  # expanded by bash, not here
  before='[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"; '
  ;;
esac

# shellcheck disable=SC2016  # $PATH is for the user's shell to expand
"$shell" -lic "${before}"'printf "\n__REX_PATH__%s__REX_END__\n" "$PATH"' </dev/null 2>/dev/null |
  sed -n 's/^__REX_PATH__\(.*\)__REX_END__$/\1/p' | tail -n 1
exit 0
