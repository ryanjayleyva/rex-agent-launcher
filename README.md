# rex-agent-launcher

**Setup walkthrough:**
[I Built a Rex Launcher for Terminal Coding Agents](https://rjleyva.com/posts/rex/i-built-a-rex-launcher-for-terminal-coding-agents/)

A launcher for [Rex](https://www.superlogical.com/rex/docs) that starts the
terminal coding agent you prefer with one keypress. Open it as a popup or as a
pane beside your work, filter by name, and start the agent in the focused pane's
directory. It remembers your last pick and can pass extra arguments such as
`--resume`. 21 agents are supported out of the box, with a menu to install the
ones you don't have yet, and you can add your own with one line in
`agents.conf`.

Open the picker in one of two views:

| View          | Key              | What it does                                    |
| ------------- | ---------------- | ----------------------------------------------- |
| Popup         | `ctrl+a>shift+y` | floats over your work                           |
| Pane on right | `ctrl+a>shift+u` | splits the focused pane, so you keep it in view |

![Rex agent launcher popup demo](assets/rex-agent-launcher-popup-preview.gif)

Runs on macOS and Linux. Requires `zsh` (`apt install zsh`, `dnf install zsh`,
or `pacman -S zsh` on Linux).

A GitHub Actions workflow runs the tests and script checks on Ubuntu and macOS
on every push. The launcher hasn't been tried by hand on a Linux desktop, and Windows
is not supported. Please [open an issue][issues] if something is off.

- Install pages open with `open` on macOS, and with `xdg-open` (or `wslview` on
  WSL) on Linux when a graphical session is available. Otherwise the picker
  prints the URL.
- The picker itself runs as `zsh -l`, which reads `~/.zshenv` and `~/.zprofile`
  but not `~/.zshrc`, and not the files bash reads. So that agents installed by
  a line in your own shell's startup files still show up, the launcher first
  asks your login shell (`$SHELL`, or zsh when that isn't usable) to run
  interactively and report its `PATH`, then uses it. That covers `PATH` set in
  `~/.zshrc`, `~/.bashrc`, or `~/.profile`. Anything those files print is
  discarded, and if the lookup fails the `PATH` Rex gave the picker is kept. If
  agents still show as not installed, set `PATH` in `~/.zprofile` (for example
  `export PATH="$HOME/.local/bin:$PATH"`). The lookup runs your startup files
  once each time the picker opens, so a slow one delays it.
- Homebrew on Linux works the same way: keep its
  `eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"` line in a startup file
  your shell reads, such as `~/.bashrc` or `~/.zprofile`, or the picker won't
  offer the Homebrew method.

## Features

- Open the picker as a popup or as a pane on the right, so you can keep your
  terminal in view while the agent runs.
- Installed agents are listed first. The rest sit in a collapsed "Not installed"
  group.
- Install a missing agent from the picker with Homebrew, curl, or npm.
- Type to filter the list by name.
- The agent you launched last is preselected and tagged `(Last used)`.
- The directory the agent will start in is shown under the title.
- The selected agent's short description shows under the list.
- Add your own agents in [`agents.conf`](agents.conf), one line each.
- Browse your Claude Code or Pi sessions in a pane on the left, preview one, and
  copy a prompt that points any other agent at it. See
  [Continue a Claude Code or Pi session in another agent](#continue-a-claude-code-or-pi-session-in-another-agent).

## Get started

1. Clone the repo into your Rex config directory:

   ```bash
   git clone https://github.com/ryanjayleyva/rex-agent-launcher \
     ~/.config/rex/rex-agent-launcher
   ```

2. Add this to `~/.config/rex/init.lua`:

   ```lua
   require("rex-agent-launcher").setup()
   ```

3. Check and reload the config:

   ```bash
   rex config check
   rex config reload
   ```

4. Press `ctrl+a>shift+y` to open the picker in a popup, or `ctrl+a>shift+u`
   to open it in a pane on the right. Select an agent and press `enter`.

The picker doesn't bind a close key. Bind `pane.close` so you can always leave
the popup or pane:

```lua
rex.bind("ctrl+a>x", "pane.close")
```

## Change the keys

The default popup key is `ctrl+a>shift+y`. Change it with `key`:

```lua
require("rex-agent-launcher").setup({ key = "ctrl+space>a" })
```

To bind it yourself, pass `key = false` and bind the `launch_agent` action:

```lua
require("rex-agent-launcher").setup({ key = false })
rex.bind("ctrl+b>a", "launch_agent")
```

## Open in a pane on the right

![Rex agent launcher pane demo](assets/rex-agent-launcher-pane-preview.gif)

`ctrl+a>shift+u` opens the same picker in a new pane to the right of the
focused one instead of a popup, so you can keep your terminal in view while the
agent runs. The `launch_agent_pane` action does this. Change the key with
`pane_key`, or the share of the width the existing pane keeps with `ratio`
(0 to 1, default `0.65`, so the picker takes the right 35%):

```lua
require("rex-agent-launcher").setup({ pane_key = "ctrl+b>u", ratio = 0.4 })
```

Pass `pane_key = false` to skip the binding and bind `launch_agent_pane`
yourself, as with `key` above. See [Change the keys](#change-the-keys).

## Picker keys

| Key             | Action                                          |
| --------------- | ----------------------------------------------- |
| `j` / `k`       | move down / up (arrow keys work too)            |
| `enter`         | launch the agent, or choose how to install it   |
| `1`-`9`         | launch the Nth installed agent                  |
| `ctrl+e`        | launch with extra arguments, such as `--resume` |
| `?` / `tab`     | show or hide the agents that are not installed  |
| `/` or a letter | filter the agents by name                       |

Any letter except `j` and `k` starts a filter and becomes its first
character. Press `/` first to filter by a name that starts with one of those.

While you filter:

| Key           | Action                                         |
| ------------- | ---------------------------------------------- |
| any character | add to the filter (digits too)                 |
| `up` / `down` | move (`ctrl+p` / `ctrl+n` work too)            |
| `enter`       | launch the selected agent                      |
| `ctrl+e`      | launch it with extra arguments                 |
| `backspace`   | delete a character, or stop filtering if empty |
| `esc`         | clear the filter and show the full list        |

## Install an agent

Press `enter` on an agent that is not installed to open the install menu. It
lists the ways to install that agent on your OS, and always ends with its
install page. Use `j` / `k` to move, `enter` to install, and `esc` to cancel.
The install runs in the picker, and when it finishes the agent moves to the
"Installed" group, ready to launch.

| Method       | macOS                                        | Linux                                     |
| ------------ | -------------------------------------------- | ----------------------------------------- |
| Homebrew     | formulae and casks, when `brew` is installed | formulae only, when `brew` is on `PATH`   |
| curl         | the vendor's install script                  | the vendor's install script               |
| npm          | `npm install -g`, when `npm` is installed    | `npm install -g`, when `npm` is on `PATH` |
| Install page | opens the docs in your browser               | opens the docs, or prints the URL         |

- Homebrew on Linux has no casks, so the agents that macOS installs with a cask
  are curl-only there.
- The curl method downloads the script first and then runs it, so a dropped
  connection can't run half a script.
- Which methods appear depends on the agent. For example, Auggie installs with
  npm only, and Trae Agent only has its install page.
- Some installers change `PATH` for new shells only. If the picker says the
  agent is installed but not on `PATH`, open a new shell.
- Windows has no installer yet, so the picker shows the install page.

The install logic lives in [`bin/install.sh`](bin/install.sh), which picks
[`lib/install/mac.sh`](lib/install/mac.sh) or
[`lib/install/linux.sh`](lib/install/linux.sh) for your OS. To check what an
agent offers on your machine, run `bin/install.sh claude --options`.

## Launch with arguments

Press `ctrl+e` on an agent to type extra arguments before it starts, for
example to resume a session. The text is split like a shell would, so quoted
values stay together. A hint line above the prompt lists the arguments that
agent accepts. Press `enter` on an empty line (or `ctrl+d`) to cancel and go
back to the list.

> [!NOTE]
> The picker starts the agent in the focused pane's directory, and a resume
> only works for sessions from that project (or other worktrees of the same
> repo). In Claude Code you can press `ctrl+a` in the `--resume` list to see
> sessions from every project, but selecting one from a different project
> doesn't resume it. Claude Code copies a `cd <dir> && claude --resume <id>`
> command to your clipboard instead, and may exit. To resume it, open the
> picker in that project's directory, or run `claude --resume <session-id>`
> with the ID. Other agents may behave differently.

Arguments go straight to the agent, so what works depends on the agent. The
agents don't share one flag, and Trae Agent can't resume at all. Run
`<agent> --help` to see what yours accepts.

| Agent        | Continue the last session | Pick a session                       | Other examples             |
| ------------ | ------------------------- | ------------------------------------ | -------------------------- |
| Aider        | `--restore-chat-history`  | none                                 | `--model <model>`          |
| Amp          | none                      | `threads continue <thread-id>`       | `--model <provider/name>`  |
| Auggie       | `--continue`              | `--resume`                           | `--model <name>`           |
| Claude Code  | `--continue`              | `--resume`                           | `--model <alias>`          |
| Cline        | none                      | `--id <session-id>`                  | `-m <model-id>`            |
| CodeBuddy    | `--continue`              | `--resume`                           | `--model <model>`          |
| Codex        | `resume --last`           | `resume`                             | `--model <name>`           |
| Copilot CLI  | `--continue`              | `--resume`                           | `--model=<model>`          |
| Crush        | `--continue`              | `--session <id>`                     | `--cwd <dir>`              |
| Cursor CLI   | `--continue`              | `--resume <chatId>`                  | `--model <model>`          |
| Droid        | `--resume`                | `--resume <sessionId>`               | `-m <id>`                  |
| Gemini CLI   | `--resume`                | `--resume <index or uuid>`           | `-m <model>`               |
| Goose        | `session --resume`        | `session --resume --session-id <id>` | `session -n <name>`        |
| Kimi Code    | `--continue`              | `--session` or `--session <id>`      | `--model <model>`          |
| Kiro CLI     | `--resume`                | `--resume-picker`                    | `--model <model>`          |
| Mistral Vibe | `--continue`              | `--resume` or `--resume <id>`        | `--agent <name>`           |
| OpenCode     | `--continue`              | `--session <id>`                     | `--model <provider/model>` |
| Pi           | `--continue`              | `--resume`                           | `--model <pattern>`        |
| Qoder CLI    | `--continue`              | `--resume [id]`                      | `-m <model>`               |
| Qwen Code    | `--continue`              | `--resume <id>`                      | `-m <model>`               |
| Trae Agent   | none                      | none                                 | `--provider <name>`        |

Notes:

- Aider replays the chat history file in the project. It isn't a session
  resume, and you can't choose a session.
- Amp's docs only show `threads continue` with a thread ID.
- Cline has no continue-last flag. Run `cline history` to list sessions.
- Codex's `resume` is a subcommand. On its own it opens a picker. Codex limits
  `--last` to the current directory unless you add `--all`.
- Goose starts sessions with the `session` subcommand, so the arguments include
  it.

This table comes from each agent's official docs and can change between
versions. The Claude Code flags were also checked against `claude --help`.

## Continue a Claude Code or Pi session in another agent

Resuming only works inside the agent that started the session. To give a
different agent the context of an earlier Claude Code or Pi session, press
`ctrl+a>shift+[`. It opens a browser of your sessions in a pane on the left,
the same size as the picker's pane on the right.

```text
╭─ ~/Developer/my-app (2) ──────────────╮
│ 2m   Add the session browser          │
│ 1d   fix the login redirect           │
├─ ~/Developer/other-app (1) ───────────┤
│ 2h   Fix login bug                    │
╰───────────────────────────────────────╯
```

Every project folder is a group, with the one for the focused pane's directory
first. Each row shows how long ago the session was last used and its title: the
one the agent gave it, or else your first message. Which agent's sessions it
lists, and where it reads them from, depends on `sessions_agent`:

| `sessions_agent`   | Sessions are read from                                        | Title                                        |
| ------------------ | ------------------------------------------------------------- | -------------------------------------------- |
| `"claude"` (default) | `~/.claude/projects` (`$CLAUDE_CONFIG_DIR/projects` if set) | the one Claude Code gave it, else your first message |
| `"pi"`             | `~/.pi/agent/sessions`                                        | the name you gave it with `/name`, else your first message |

```lua
require("rex-agent-launcher").setup({ sessions_agent = "pi" })
```

A Pi session is a tree in one file, so the preview also shows a branch you went
back from.

| Key         | Action                                                      |
| ----------- | ----------------------------------------------------------- |
| `j` / `k`   | move down / up (arrow keys work too)                        |
| `g` / `G`   | jump to the first / last session                            |
| `space`     | show or hide a preview of the session's latest messages     |
| `enter`     | copy the prompt below and keep the browser open             |
| `esc`       | close the preview, or close the browser when it is closed   |
| `q`         | close the browser                                           |

The prompt it copies is:

```text
Read /Users/you/.claude/projects/<project>/<session-id>.jsonl for context on the previous task.
```

For Pi the path is `/Users/you/.pi/agent/sessions/--<project>--/<timestamp>_<session-id>.jsonl`.

A green "Copied" line shows under the preview. The browser stays open, so you
can paste the prompt into any agent that can read files, for example one you
open with `ctrl+a>shift+u`, and come back for another session. Close it with
`q`.

The path is absolute because an agent's file reader may not expand `~`.

The copy goes to your clipboard with the system's tool (`pbcopy`, `wl-copy`,
`xclip`, or `xsel`) and with an escape sequence that Rex handles itself, so it
also works over ssh and on Linux without a clipboard tool.

Titles and the preview need [`jq`](https://jqlang.org). Without it the rows show
the session ID and the preview says to install it.

Change the key with `sessions_key`, or pass `sessions_key = false` and bind the
`browse_sessions` action yourself. The pane uses the same `ratio` as the picker.

```lua
require("rex-agent-launcher").setup({ sessions_key = "ctrl+b>s" })
```

> [!WARNING]
> The prompt only holds the path, but the transcript it points to has everything
> that was shown in that session, including any tokens or secrets. It never
> leaves your machine unless the agent you paste it into sends it to its model.

Without Rex, [`bin/handoff`](bin/handoff) prints and copies the same prompt. It
uses the Claude Code session it runs in, or else the most recent one for the
current directory, or the session ID or `.jsonl` transcript file you pass. Add
`--agent pi` to look in Pi's sessions instead. Pi sets no session ID in its
environment, so it uses the most recent session for the current directory, or
the ID or file you pass.

## Uninstall

Remove the `require` line from `~/.config/rex/init.lua` and reload.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, where help is needed, and
how to name a pull request.

## Feedback

Found a bug or have an idea? [Open an issue][issues] or
[send a pull request][pulls].

[issues]: https://github.com/ryanjayleyva/rex-agent-launcher/issues
[pulls]: https://github.com/ryanjayleyva/rex-agent-launcher/pulls

## License

[Apache License 2.0](LICENSE)
