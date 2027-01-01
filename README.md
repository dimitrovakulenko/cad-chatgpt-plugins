# CAD Plugins for ChatGPT and Codex

[Drawing MCP Server](https://dmytro-prototypes.net/products/drawing-mcp-server) opens, edits and renders local DWG and DXF files without AutoCAD. It requires Node.js 18+ with `npx` on PATH. Start a session in the folder containing your drawings. Use `cad.list_roots` to check the folder and `cad.save_as` to save a new DWG.

[Control for AutoCAD](https://github.com/dimitrovakulenko/cad-control-chatgpt-plugin) connects ChatGPT desktop and Codex to a live AutoCAD session on your machine.

## Install

On first launch, Control downloads the server and AutoCAD plugin from npm.
If a suitable Node.js and npx are unavailable, it first downloads a private
Node.js runtime from nodejs.org and verifies its SHA-256 checksum. No system
installation is required. Reconnect if the first download times out.

Add the marketplace with the Codex CLI.

```sh
codex plugin marketplace add dimitrovakulenko/cad-chatgpt-plugins
```

- **ChatGPT desktop.** Restart the app, open **Plugins**, and install **Drawing MCP Server** or **Control for AutoCAD** from **CAD Plugins**. Select the plugin in a local Work chat.
- **Codex CLI.** Run `codex plugin add cad-drawing@cad-chatgpt-plugins` or `codex plugin add cad-control@cad-chatgpt-plugins` and start a new local session.

Control requires AutoCAD 2025, 2026, or 2027 on Apple Silicon macOS or Windows x64. See the [Control setup instructions](https://github.com/dimitrovakulenko/cad-control-chatgpt-plugin#install) for first use and sign-in.
