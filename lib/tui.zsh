# What the terminal UIs of agent-picker and session-browser share: reading a
# key, and showing a key hint in the footer.
#
# Sourced by bin/agent-picker and bin/session-browser. It only defines
# functions. key_hint uses the $accent, $dim and $reset colors that the script
# sets, and read_key sets $key for the script to act on.

# Read one key into $key. Name the keys that need it: "up", "down", and
# "escape" for a lone escape. Other escape sequences become an empty key.
read_key() {
  local sequence="" next
  read -rsk1 key || return 1
  [[ $key == $'\e' ]] || return 0

  # A lone escape key has nothing after it.
  if ! read -rsk1 -t 0.05 next; then
    key=escape
    return 0
  fi

  # Read the rest of the sequence: "[" runs up to a letter or "~" ("[A",
  # "[3~"), and "O" is followed by one more character ("OA").
  sequence=$next
  if [[ $next == '[' ]]; then
    while read -rsk1 -t 0.05 next; do
      sequence+=$next
      [[ $next == [A-Za-z~] ]] && break
    done
  elif [[ $next == 'O' ]]; then
    read -rsk1 -t 0.05 next && sequence+=$next
  fi

  case $sequence in
    '[A'|'OA') key=up ;;
    '[B'|'OB') key=down ;;
    *) key="" ;;
  esac
}

# Show one key and what it does, such as "enter copy".
key_hint() {
  print -rn -- "${accent}$1${reset}${dim} $2${reset}"
}
