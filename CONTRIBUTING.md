# Contributing

Thanks for wanting to help. This project is small, and the most useful help
right now is session support for more agents.

## Where help is needed

The launcher itself already lists many agents in [`agents.conf`](agents.conf).
What is agent-specific is reading an agent's past sessions, which
[`bin/handoff`](bin/handoff) and [`bin/session-browser`](bin/session-browser)
do today for Claude Code only.

| Agent       | Session support | Who                 |
|-------------|-----------------|---------------------|
| Claude Code | Done            | maintainer          |
| Pi          | In progress     | maintainer          |
| OpenCode    | In progress     | maintainer          |
| Any other   | Help wanted     | open an issue first |

Please don't start on Pi or OpenCode. For any other agent, open an issue
saying which one you'll take, so two people don't build the same thing.

## Other ideas are welcome

Ideas beyond agent support are welcome too, for as long as they fit the
project: a launcher and session tools for terminal coding agents, running in
Rex. If you're unsure whether something fits, open an issue and ask before you
write code.

## Adding session support for an agent

Use the Claude Code implementation as the reference. For a new agent, work out:

1. Where its session files live, and how to find the ones for a directory.
2. How a session's title and latest messages can be read from them.
3. What prompt lets another agent pick the task up from that session.

Then add:

- A way for `handoff` to print and copy that prompt for the agent's sessions.
- A way for `session-browser` to list, preview and copy them.
- A short section in the README, like the one for Claude Code, naming the
  folder the sessions are read from and what the prompt contains.

Nothing is copied out of a session. The prompt only points at the transcript on
the user's machine, so keep it that way.

## Development setup

After cloning, enable the pre-commit hook, which validates `init.lua` with
`rex config check`:

```sh
git config core.hooksPath .githooks
```

The scripts run on macOS and Linux, so please don't use tools that exist on
only one of them without a fallback.

## Submitting changes

- Make one addition per pull request.
- Name the branch and the pull request `add-<addition>`, for example
  `add-claude-code-session-browser` or `add-pi-session-browser`.
- Say in the description how you tried it and on which system.
- Update the README when behavior or keys change.

## Reporting bugs

[Open an issue](https://github.com/ryanjayleyva/rex-agent-launcher/issues) with
what you ran, what you expected, and what happened.
