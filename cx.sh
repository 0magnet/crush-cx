# crush-cx: CX for Crush. Adds the cxos MCP server (compile and run CX
# programs as tasks), the CX agent server MCP server (run CX agents such
# as cx-agent in sandboxes) and the cx skill (the CX language in brief).
#
# Each server is added only when it can be reached:
#   CX_CXOS_URL          an HTTP cxos (cxos -mcp-http), else cxos on PATH over stdio
#   CX_AGENT_SERVER_URL  an HTTP agent server MCP (agent-server-cli mcp -listen),
#                        else agent-server-cli on PATH over stdio
#   CX_AGENT_SERVER_TOKEN_FILE  the agent server API token, when not the default

plugin_dir=$(cd "$(dirname "$CRUSH_PLUGIN_FILE")" 2>/dev/null && pwd)

if [ -n "$CX_CXOS_URL" ]; then
  mcp add cxos --type http --url "$CX_CXOS_URL" --timeout 180
elif cxos_path=$(command -v cxos || command -v t13-cx-command-cxos); then
  mcp add cxos --command "$cxos_path" --args -mcp
fi

if [ -n "$CX_AGENT_SERVER_URL" ]; then
  mcp add cx-agent-server --type http --url "$CX_AGENT_SERVER_URL" --timeout 600
elif agent_cli_path=$(command -v agent-server-cli); then
  if [ -n "$CX_AGENT_SERVER_TOKEN_FILE" ]; then
    mcp add cx-agent-server --command "$agent_cli_path" --args -token-file --args "$CX_AGENT_SERVER_TOKEN_FILE" --args mcp --timeout 600
  else
    mcp add cx-agent-server --command "$agent_cli_path" --args mcp --timeout 600
  fi
fi

if [ -n "$plugin_dir" ] && [ -d "$plugin_dir/skills" ]; then
  option skill-path "$plugin_dir/skills"
fi
