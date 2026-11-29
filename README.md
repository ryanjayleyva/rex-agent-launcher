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
| `backspace`   | delete a character, or stop filtering if empty |
| `esc`         | clear the filter and show the full list        |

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
