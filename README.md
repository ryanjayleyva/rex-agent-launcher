# rex-agent-launcher

![Rex agent launcher preview](assets/rex-agent-launcher-preview.webp)

A popup for [Rex](https://www.superlogical.com/rex/docs) that lists terminal
coding agents and launches the one you pick in the focused pane's directory.
Agents that aren't installed link to their install page.

Requires `zsh` and macOS. Linux is untested: the picker should run, but it can
only print install URLs, not open them.

## Install

1. Clone the repo into your Rex config directory:

   ```bash
   git clone https://github.com/ryanjayleyva/rex-agent-launcher ~/.config/rex/rex-agent-launcher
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

4. Press `ctrl+a>shift+y` to open the picker.

To uninstall, remove the `require` line and reload.

## Keybinding

`setup()` binds `ctrl+a>shift+y` to the `launch_agent` action. Change the chord
with `key`:

```lua
require("rex-agent-launcher").setup({ key = "ctrl+space>a" })
```

If you already bind a chord to `launch_agent`, or want to bind it yourself, pass
`key = false`:

```lua
require("rex-agent-launcher").setup({ key = false })
rex.bind("ctrl+b>a", "launch_agent")
```

The picker doesn't bind a close key. Bind `pane.close` so you can always leave
the popup:

```lua
rex.bind("ctrl+a>x", "pane.close")
```

## Picker keys

| Key       | Action                                     |
| --------- | ------------------------------------------ |
| `j` / `k` | move down / up (arrow keys work too)       |
| `enter`   | launch the agent, or open its install page |
| `1`-`9`   | launch the Nth installed agent             |
| `i` / `tab` | show or hide the agents that are not installed |

## Options

```lua
require("rex-agent-launcher").setup({
  key = "ctrl+a>shift+y",          -- chord that opens the picker, or false
  agents = "/path/to/agents.conf", -- your own agent list
  bounds = { 0.1, 0.1, 0.8, 0.8 }, -- popup { x, y, width, height }
})
```

## Add an agent

Edit [`agents.conf`](agents.conf), or copy it and point `agents` at the copy.
One agent per line:

```
Display name|binary[,alt-binary]|install url
```

The first binary found on your login shell's `PATH` counts as installed. Blank
lines and lines starting with `#` are ignored.

## License

[Apache License 2.0](LICENSE)
