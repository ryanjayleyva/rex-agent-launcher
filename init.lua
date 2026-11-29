-- rex-agent-launcher: a picker for terminal coding agents, opened either as a
-- popup or as a pane on the right of the focused pane.
--
--   require("rex-agent-launcher").setup()
--   require("rex-agent-launcher").setup({ key = "ctrl+a>shift+y", pane_key = "ctrl+a>shift+u" })
--
-- Options (all optional):
--   key       chord that opens the picker in a popup; false to skip binding.
--             Default "ctrl+a>shift+y"
--   pane_key  chord that opens the picker in a pane on the right; false to
--             skip binding. Default "ctrl+a>shift+u"
--   agents    path to your own agents file (see agents.conf).
--             Default: agents.conf shipped with this repo
--   bounds    popup size as { x, y, width, height } fractions.
--             Default { 0.1, 0.1, 0.8, 0.8 }
--   ratio     share of the width the existing pane keeps when the picker opens
--             on the right, between 0 and 1. Default 0.65

local M = {}

-- The picker is a zsh script. zsh ships with macOS but not with most Linux
-- distributions, so say so in the popup instead of letting it close silently.
local launcher = [[
if ! command -v zsh >/dev/null 2>&1; then
  printf 'rex-agent-launcher needs zsh.\n'
  printf 'Install it (apt install zsh, dnf install zsh, pacman -S zsh), then try again.\n'
  printf 'Press enter to close.\n'
  read -r _
  exit 1
fi
exec zsh -l "$@"
]]

local function root()
	local source = debug.getinfo(1, "S").source:gsub("^@", "")
	return source:match("^(.*)/init%.lua$") or "."
end

-- Where the focused terminal is. Rex's `pwd` only knows a directory the shell
-- has announced (OSC 7), so it is empty for shells without that integration.
-- Fall back to asking the OS where the foreground program, then the shell,
-- actually is. Returns nil when nothing is known.
local function focused_cwd(block_id)
	local args = { block_id = block_id }

	local ok, pwd = pcall(rex.block.call, "com.superlogical.terminal", "pwd", args)
	if ok and pwd and pwd.pwd then
		return pwd.pwd
	end

	local ok_process, info = pcall(rex.block.call, "com.superlogical.terminal", "process", args)
	if ok_process and info then
		if info.foreground and info.foreground.cwd then
			return info.foreground.cwd
		end
		local shell = info.ancestors and info.ancestors[1]
		if shell and shell.cwd then
			return shell.cwd
		end
	end

	return nil
end

function M.setup(opts)
	opts = opts or {}
	local dir = root()
	local picker = dir .. "/bin/agent-picker"
	local agents = opts.agents or (dir .. "/agents.conf")
	local bounds = opts.bounds or { 0.1, 0.1, 0.8, 0.8 }
	local ratio = opts.ratio or 0.65
	local key = opts.key
	if key == nil then
		key = "ctrl+a>shift+y"
	end
	local pane_key = opts.pane_key
	if pane_key == nil then
		pane_key = "ctrl+a>shift+u"
	end

	-- The picker block is the same in both views; only where it opens differs.
	local function picker_layout(ctx)
		return rex.layout.block({
			flavor = "com.superlogical.terminal.shell",
			options = {
				cwd = focused_cwd(ctx.block_id),
				command = { "sh", "-c", launcher, "sh", picker, agents },
			},
		})
	end

	rex.action({
		name = "launch_agent",
		title = "Launch Agent",
		category = "Agents",

		run = function(ctx)
			return rex.session.new_layer({
				bounds = bounds,
				focus = true,
				layout = picker_layout(ctx),
			})
		end,
	})

	rex.action({
		name = "launch_agent_pane",
		title = "Launch Agent in Pane",
		category = "Agents",

		run = function(ctx)
			return rex.session.new_split({
				anchor_id = ctx.block_id,
				direction = "horizontal",
				side = "after",
				ratio = ratio,
				focus = true,
				layout = picker_layout(ctx),
			})
		end,
	})

	if key then
		rex.bind(key, "launch_agent")
	end
	if pane_key then
		rex.bind(pane_key, "launch_agent_pane")
	end
end

return M
