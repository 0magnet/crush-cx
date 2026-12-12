# crush-cx

CX for [Crush](https://github.com/charmbracelet/crush). A Crush plugin that
lets the agent write and run programs in the
[CX language](https://github.com/skycoin/skycoin-cx) and run CX agents.

It adds:

- the `cxos` MCP server, which compiles and runs CX programs as tasks
  (`task_run`, `task_start`, `task_list`, `task_output_read`, `task_stop`
  and more)
- the `cx-agent-server` MCP server, which runs CX agents such as cx-agent in
  sandboxes of a [skycoin-cx-agents](https://github.com/skycoin/skycoin-cx-agents)
  agent server (`sandbox_create`, `run_start`, `run_send`, `file_read`,
  `run_diff` and more)
- the `cx` skill: the CX language in brief, so the model writes CX and not
  Go, and how to use the two servers

## Install

```
crush plugin install 0magnet/crush-cx
```

Add `--project` to install it into `.crush/plugins` of one project. Crush
1.0 or newer is needed.

Each server is added only when it can be reached, so install what you want
to use:

```
# cxos (the cxos command is named t13-cx-command-cxos when go installed)
go install github.com/skycoin/skycoin-cx/t12-cx-runtime-cxos/t13-cx-command-cxos@latest

# the agent server and its CLI, see skycoin-cx-agents agent-server-main-go/README.md
```

| Variable | Use |
|---|---|
| `CX_CXOS_URL` | an HTTP cxos (`cxos -mcp-http`), in place of `cxos -mcp` from PATH |
| `CX_AGENT_SERVER_URL` | an HTTP agent server MCP (`agent-server-cli mcp -listen`), in place of `agent-server-cli mcp` from PATH |
| `CX_AGENT_SERVER_TOKEN_FILE` | the agent server API token, when it is not in the default place |

With the two URLs, Crush can use a cxos and an agent server on another
machine, such as a skywire visor serving them over dmsg with
`skywire cli serve`. Over HTTP, cxos takes CX source text only and refuses
the `osproc` and `net` libraries.

## Try it

```
crush run "Write a CX program that prints the first 10 Fibonacci numbers and run it."
crush run "Have cx-agent write and run squares.cx in a new sandbox, and show its output."
```

Like every Crush plugin, `cx.sh` runs with your permissions when Crush
starts. Read it first: it only adds the two MCP servers and writes the skill
to `~/.cache/crush-cx/skills` (Crush installs only the .sh files of a
plugin repository, so the skill text is inside `cx.sh`).
