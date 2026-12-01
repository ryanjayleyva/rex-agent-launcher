# The Claude Code reader for session-browser: where Claude Code keeps its
# sessions, and how to read a title, a directory and the latest messages from
# one.
#
# Sourced by bin/session-browser. It only defines functions and constants. A
# reader for another agent provides the same names:
#   agent_name                     the agent, as in "No Claude Code sessions"
#   browser_title                  the title at the top of the browser
#   default_projects_directory     the folder to read when none is given
#   load_sessions                  fill the session_* and project_* arrays of
#                                  session-browser from $projects_directory
#   project_folder_for DIR         print the project folder for a directory
#   read_session_title FILE        print the title of a session, or nothing
#   read_project_directory FILE    print the directory a session ran in
#   read_latest_messages FILE N    print the last N messages of a session
#
# Claude Code keeps one folder per project in $CLAUDE_CONFIG_DIR/projects, or
# ~/.claude/projects, with one JSONL transcript per session in it.
# read_session_title and read_latest_messages need jq, and session-browser only
# calls them when it is installed.

agent_name="Claude Code"
browser_title="Claude Sessions"
default_projects_directory=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects

# Read every session in the projects folder. Subagent transcripts live deeper,
# in a folder named after their session, so they are not listed.
load_sessions() {
  local file folder project stamp

  # (N.om): no error when nothing matches, plain files only, newest first.
  for file in $projects_directory/*/*.jsonl(N.om); do
    folder=${file:h:t}
    project=${project_for_folder[$folder]:-0}
    if (( project == 0 )); then
      project_folders+=($folder)
      project=${#project_folders}
      project_for_folder[$folder]=$project
      # The files come newest first, so a project's first one is its newest.
      project_newest_session+=($(( ${#session_files} + 1 )))
      project_session_counts+=(0)
    fi
    (( project_session_counts[project]++ ))

    zstat -A stamp +mtime $file
    session_files+=($file)
    session_ids+=(${${file:t:r}//[[:cntrl:]]/ })
    session_projects+=($project)
    session_times+=($stamp[1])
  done
  session_count=${#session_files}
}

# Print the name of the folder Claude Code keeps a directory's sessions in. It
# is the directory with every character that is not a letter or digit replaced
# by a dash. handoff has the same rule in project_directory_for.
project_folder_for() {
  print -r -- ${1//[^a-zA-Z0-9]/-}
}

# Print the last title Claude Code gave the session in file $1, which is the
# current one. Prints nothing when it has none.
read_ai_title() {
  local line=$(grep -E '"type": ?"ai-title"' $1 | tail -n 1)
  [[ -n $line ]] || return 0
  print -r -- $line | jq -r '.aiTitle // empty' 2>/dev/null
}

# Print the first message you typed in the session in file $1. A message you
# typed has a string for its content, and a tool result has a list. Only the
# first few candidates are read, so a long session is not.
read_first_prompt() {
  grep -E '"kind": ?"human"' $1 | head -n 20 |
    jq -r 'select((.message.content | type) == "string") | .message.content' \
      2>/dev/null |
    head -n 1
}

# Print the title of the session in file $1: the one Claude Code gave it, else
# the first message you typed. Prints nothing when it has neither.
read_session_title() {
  local title=$(read_ai_title $1)
  [[ -n $title ]] || title=$(read_first_prompt $1)
  print -r -- $title
}

# Print the directory the session in file $1 ran in, from its first "cwd". The
# folder name alone can't be turned back into a path: dashes in it may have
# been slashes, dots, or dashes.
read_project_directory() {
  local line dir
  line=$(grep -m 1 -o -E '"cwd": ?"[^"]*"' $1)
  dir=${line#*:}
  dir=${${dir# }#\"}
  dir=${dir%\"}
  print -r -- $dir
}

# Print the last $2 messages of the session in file $1: the ones you typed, and
# the text of what Claude answered, as "you: ..." and "ai: ..." lines.
# Whitespace, including newlines, becomes a single space so a message is one
# line. Each line of the transcript is parsed alone, so a damaged one costs
# only itself.
read_latest_messages() {
  jq -rR '
    def flat: gsub("\\s+"; " ");
    fromjson? | (select(.type == "user" and .origin.kind == "human"
                        and ((.message.content | type) == "string"))
                  | "you: " + (.message.content | flat)),
                (select(.type == "assistant")
                  | .message.content[]? | select(.type == "text")
                  | "ai: " + (.text | flat))
  ' $1 2>/dev/null | tail -n $2
}
