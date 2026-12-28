---
name: mcp-musescore
description: Use the ghchen99/mcp-musescore MCP server to inspect, navigate, compose, and edit an open MuseScore score through its QML WebSocket plugin.
metadata:
  short-description: Control an open MuseScore score
---

# MuseScore MCP

Use this skill when a user asks to inspect, compose, edit, navigate, or analyze a score in MuseScore through the configured `musescore` MCP server.

## Read the right detail

- Read [references/tools.md](references/tools.md) before choosing a tool or constructing a batch sequence. It is the source of truth for the 108 public MCP tools, parameters, defaults, and upstream README discrepancies.
- Read [references/architecture.md](references/architecture.md) when diagnosing connection, plugin, broker, port, response-envelope, or MuseScore-version problems.

## Routing rule

Prefer a purpose-built CLI command when it is actually available in the current environment for the requested operation. If no such CLI command is available, use the public MCP tools documented in `references/tools.md`. Never invent a MuseScore CLI command.

## Preconditions and startup

- MuseScore Studio must be open with a score loaded.
- Enable **MuseScore MCP (multi-score)** in Home → Plugins.
- Start the bridge in the MCP tab of each score. Open the tab from **Plugins → MuseScore MCP (multi-score)**. The local broker uses port 8766.
- The workstation configuration registers the MCP server as `musescore` for Claude Code. The agent starts the server. Do not start, install, or configure a server yourself.
- If the `musescore` tools are not available in this session, tell the user and stop. Only the personal Mac has the server.
- Call `list_musescore_instances`, then `select_musescore_instance`, before editing. Call `ping_musescore` to check the selected bridge.

If a tool reports `Not connected to MuseScore`, do not retry mutations blindly: start or reconnect the MuseScore plugin, list and select the instance again, call `ping_musescore`, and only then continue.

## Operating sequence

1. List and select the intended instance, then call `ping_musescore` to verify that bridge.
2. Call `get_score` before editing so the current title, measures, staves, and score state are known.
3. Use navigation and selection tools to place the cursor precisely.
4. Use a direct mutation for one or two deliberate edits; use `processSequence` for a known batch.
5. Call `get_score` or a navigation tool after each mutation batch and report what was verified.
6. For requested file operations, use `save_score`, `save_score_copy`, or `export_score`. Check the returned path and result.

## Guardrails

- Do not claim that an edit succeeded without a follow-up read from MuseScore.
- Preserve the user's score, cursor, and selection unless the requested operation changes them.
- Confirm pitch, duration, staff, voice, measure, and cursor-advance intent before destructive or cumulative edits.
- Use `undo` when a just-made mutation is wrong and the score state is still safe to reverse.
- Treat the JSON returned by the bridge as authoritative. The upstream README contains historical names that are not currently registered public MCP tools; do not call them unless the repository exposes them in the current version.
- `processSequence` is camelCase because that is the registered Python tool name. Its inner `action` values are also camelCase QML actions; see the reference for the supported set.

## Portability

This folder is a normal `SKILL.md` skill for Claude Code and compatible loaders. The skill does not embed secrets, API keys, or machine-specific absolute paths.
