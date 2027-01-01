# CAD Plugins for ChatGPT and Codex

[Drawing MCP Server](https://dmytro-prototypes.net/products/drawing-mcp-server) opens, edits and renders local DWG and DXF files without AutoCAD. It supports Apple Silicon macOS and x64 or ARM64 Windows and Linux. Start a session in the folder containing your drawings. Use `cad.list_roots` to check the folder and `cad.save_as` to save a new DWG.

[Control for AutoCAD](https://github.com/dimitrovakulenko/cad-control-chatgpt-plugin) connects ChatGPT desktop and Codex to a live AutoCAD session on your machine.

## Install

Both plugins use npm to start their servers. Control also installs the AutoCAD plugin.
If Node.js 18+ and npx are unavailable, each plugin downloads a private Node.js
runtime from nodejs.org, verifies its SHA-256 checksum and reuses it on later
launches. Drawing uses Git’s shell to keep the session folder accessible and
stores Node.js under `~/.cache/cad-drawing` on macOS and Linux, or
`%CODEX_HOME%\cache\cad-drawing` on Windows. Keep Git on PATH (Git for Windows
on Windows). Linux also needs curl, tar, gzip and sha256sum.
Reconnect if the first download times out.

Add the marketplace with the Codex CLI.

```sh
codex plugin marketplace add dimitrovakulenko/cad-chatgpt-plugins
```

- **ChatGPT desktop.** Restart the app, open **Plugins**, and install **Drawing MCP Server** or **Control for AutoCAD** from **CAD Plugins**. Select the plugin in a local Work chat.
- **Codex CLI.** Run `codex plugin add cad-drawing@cad-chatgpt-plugins` or `codex plugin add cad-control@cad-chatgpt-plugins` and start a new local session.

Control requires AutoCAD 2025, 2026, or 2027 on Apple Silicon macOS or Windows x64. See the [Control setup instructions](https://github.com/dimitrovakulenko/cad-control-chatgpt-plugin#install) for first use and sign-in.
