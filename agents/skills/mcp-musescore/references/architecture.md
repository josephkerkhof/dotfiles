# Architecture and connection model

```text
MCP host → stdio → server.py → MultiMuseScoreClient → /client
                                                          ↘
                                                127.0.0.1:8766
                                                          ↗
MuseScore windows → musescore-mcp-multi.qml → /plugin
```

## Startup

1. Enable **MuseScore MCP (multi-score)** in Home → Plugins.
2. Open a score and click **Start bridge** in the **MCP** tab next to Properties, Layout and Palettes. Repeat in each window that must connect.
3. Call `list_musescore_instances` through the stdio server. This can start the broker. Allow time for the plugin to connect.
4. Select the instance with `select_musescore_instance`, then verify it with `ping_musescore` and `get_score`.

Closing the tab keeps the bridge connected. Reopen it from **Plugins → MuseScore MCP (multi-score)**. Click **Stop** to disconnect that window.

The workstation activation copies these plugin files to `~/Documents/MuseScore4/Plugins`:

- `musescore-mcp-websocket.qml`, installed as `musescore-mcp-multi.qml`
- `MuseScoreBridgeState.js`
- `mcp-dock-panel.qml`

The wrapper starts `server.py` with `uv` and installs dependencies into `~/.cache/mcp-musescore/venv`.

## Routing

- `src/client/multi_client.py` keeps instance and document IDs for the session. A read with an explicit instance ID leaves the selected editing target unchanged.
- `src/bridge/broker.py` tracks plugin connections. Each request carries a correlation ID. Commands for one window execute serially.
- The plugin checks the expected document ID before dispatching an action. Its source is `musescore-mcp-websocket.qml`.
- Upstream tools unwrap the plugin response. Some local tools expose the original `status` and `result` envelope. Check both top-level and nested errors.
- `src/client/websocket_client.py` also supports the direct transport used by the upstream regression tests.

## Diagnostics

- For an empty listing, check the MCP tab in the intended window and inspect `.runtime/broker.log`. Run the skill's check script after the broker starts.
- After a disconnect or document change, list and select again. If an edit outcome is unknown, read the affected passage before you continue.
- For unknown commands, verify that the server and installed QML files came from the same revision. Restart MuseScore after you update the plugins, and restart the MCP host after you change Python code.
- A server start failure can be a dependency install failure in `~/.cache/mcp-musescore/venv`. The first start needs network access. Ask the user to check the agent's MCP log.
- The upstream plugin also has an optional autostart extension hook. This workstation configuration does not install it; open the MCP tab from the Plugins menu.
