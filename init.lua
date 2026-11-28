-- rex-agent-launcher: a popup picker for terminal coding agents.
--
--   require("rex-agent-launcher").setup()
--   require("rex-agent-launcher").setup({ key = "ctrl+a>shift+y" })
--
-- Options (all optional):
--   key      chord that opens the picker; false to skip binding.
--            Default "ctrl+a>shift+y"
--   agents   path to your own agents file (see agents.conf).
--            Default: agents.conf shipped with this repo
--   bounds   popup size as { x, y, width, height } fractions.
--            Default { 0.1, 0.1, 0.8, 0.8 }

local M = {}

local function root()
	local source = debug.getinfo(1, "S").source:gsub("^@", "")
	return source:match("^(.*)/init%.lua$") or "."
end

function M.setup(opts)
	opts = opts or {}
	local dir = root()
	local picker = dir .. "/bin/agent-picker"
	local agents = opts.agents or (dir .. "/agents.conf")
	local bounds = opts.bounds or { 0.1, 0.1, 0.8, 0.8 }
	local key = opts.key
	if key == nil then
		key = "ctrl+a>shift+y"
	end

	rex.action({
		name = "launch_agent",
		title = "Launch Agent",
		category = "Agents",

		run = function(ctx)
			local pwd = rex.block.call("com.superlogical.terminal", "pwd", { block_id = ctx.block_id })
			local cwd = pwd and pwd.pwd

			return rex.session.new_layer({
				bounds = bounds,
				focus = true,
				layout = rex.layout.block({
					flavor = "com.superlogical.terminal.shell",
					options = { cwd = cwd, command = { "zsh", "-l", picker, agents } },
				}),
			})
		end,
	})

	if key then
		rex.bind(key, "launch_agent")
	end
end

return M
