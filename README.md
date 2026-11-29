# rex-agent-launcher

![Rex agent launcher preview](assets/rex-agent-launcher-preview.webp)

A popup for [Rex](https://www.superlogical.com/rex/docs) that lists terminal
coding agents and launches the one you pick in the focused pane's directory.
Agents that aren't installed link to their install page.

Runs on macOS and Linux. Requires `zsh` (`apt install zsh`, `dnf install zsh`,
or `pacman -S zsh` on Linux).

The Linux support is untested on real machines. Please
[open an issue][issues] if something is off.

- Install pages open with `open` on macOS, and with `xdg-open` (or `wslview` on
  WSL) on Linux when a graphical session is available. Otherwise the picker
  prints the URL.
- The picker starts as `zsh -l`, which reads `~/.zshenv` and `~/.zprofile` but
  not `~/.zshrc`. Set `PATH` there (for example
  `export PATH="$HOME/.local/bin:$PATH"`) or installed agents show as not
  installed.

## Features

- Installed agents are listed first. The rest sit in a collapsed "Not installed"
  group.
- Type to filter the list by name.
- The agent you launched last is preselected and tagged `(Last used)`.
- The directory the agent will start in is shown under the title.
- The selected agent's short description shows under the list.
- Add your own agents in [`agents.conf`](agents.conf), one line each.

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

4. Press `ctrl+a>shift+y` to open the picker, select an agent, and press
   `enter`.

The picker doesn't bind a close key. Bind `pane.close` so you can always leave
the popup:

```lua
rex.bind("ctrl+a>x", "pane.close")
```

## Change the key

The default key is `ctrl+a>shift+y`. Change it with `key`:

```lua
require("rex-agent-launcher").setup({ key = "ctrl+space>a" })
```

To bind it yourself, pass `key = false` and bind the `launch_agent` action:

```lua
require("rex-agent-launcher").setup({ key = false })
rex.bind("ctrl+b>a", "launch_agent")
```

## Picker keys

| Key             | Action                                         |
| --------------- | ---------------------------------------------- |
| `j` / `k`       | move down / up (arrow keys work too)           |
| `enter`         | launch the agent, or open its install page     |
| `1`-`9`         | launch the Nth installed agent                 |
| `ctrl+e`        | launch with extra arguments, such as `--resume` |
| `?` / `tab`     | show or hide the agents that are not installed |
| `/` or a letter | filter the agents by name                      |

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

| Agent        | Continue the last session   | Pick a session                   | Other examples              |
| ------------ | --------------------------- | -------------------------------- | --------------------------- |
| Aider        | `--restore-chat-history`[^1] | none                            | `--model <model>`           |
| Amp          | none[^2]                    | `threads continue <thread-id>`   | `--model <provider/name>`   |
| Auggie       | `--continue`                | `--resume`                       | `--model <name>`            |
| Claude Code  | `--continue`                | `--resume`                       | `--model <alias>`           |
| Cline        | none[^3]                    | `--id <session-id>`              | `-m <model-id>`             |
| CodeBuddy    | `--continue`                | `--resume`                       | `--model <model>`           |
| Codex        | `resume --last`[^4]         | `resume`                         | `--model <name>`            |
| Copilot CLI  | `--continue`                | `--resume`                       | `--model=<model>`           |
| Crush        | `--continue`                | `--session <id>`                 | `--cwd <dir>`               |
| Cursor CLI   | `--continue`                | `--resume <chatId>`              | `--model <model>`           |
| Droid        | `--resume`                  | `--resume <sessionId>`           | `-m <id>`                   |
| Gemini CLI   | `--resume`                  | `--resume <index or uuid>`       | `-m <model>`                |
| Goose        | `session --resume`[^5]      | `session --resume --session-id <id>` | `session -n <name>`     |
| Kimi Code    | `--continue`                | `--session` or `--session <id>`  | `--model <model>`           |
| Kiro CLI     | `--resume`                  | `--resume-picker`                | `--model <model>`           |
| Mistral Vibe | `--continue`                | `--resume` or `--resume <id>`    | `--agent <name>`            |
| OpenCode     | `--continue`                | `--session <id>`                 | `--model <provider/model>`  |
| Pi           | `--continue`                | `--resume`                       | `--model <pattern>`         |
| Qoder CLI    | `--continue`                | `--resume [id]`                  | `-m <model>`                |
| Qwen Code    | `--continue`                | `--resume <id>`                  | `-m <model>`                |
| Trae Agent   | none                        | none                             | `--provider <name>`         |

[^1]: Aider replays the chat history file in the project. It isn't a session
    resume, and you can't choose a session.
[^2]: Amp's docs only show `threads continue` with a thread ID.
[^3]: Cline has no continue-last flag. Run `cline history` to list sessions.
[^4]: `resume` is a subcommand. On its own it opens a picker. Codex limits
    `--last` to the current directory unless you add `--all`.
[^5]: Goose starts sessions with the `session` subcommand, so the arguments
    include it.

This table comes from each agent's official docs and can change between
versions. The Claude Code flags were also checked against `claude --help`.

## Uninstall

Remove the `require` line from `~/.config/rex/init.lua` and reload.

## Contributing

After cloning, enable the pre-commit hook, which validates `init.lua`
with `rex config check`:

```sh
git config core.hooksPath .githooks
```

## Feedback

Found a bug or have an idea? [Open an issue][issues] or
[send a pull request][pulls].

[issues]: https://github.com/ryanjayleyva/rex-agent-launcher/issues
[pulls]: https://github.com/ryanjayleyva/rex-agent-launcher/pulls

## License

[Apache License 2.0](LICENSE)
