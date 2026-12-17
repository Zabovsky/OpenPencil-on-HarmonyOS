<p align="center">
  <img src="https://openpencil.dev/brand/app-icon.svg" width="72" height="72" alt="">
</p>

<h1 align="center">OpenPencil</h1>

<p align="center">
  <a href="./README.md"><b>English</b></a> ·
  <a href="./README.ru.md">Русский</a>
</p>

<p align="center">
  Community fork of <a href="https://github.com/open-pencil/open-pencil">open-pencil/open-pencil</a>.<br>
  Open-source design editor for <code>.fig</code>, <code>.pen</code>, and <code>.sketch</code>, with built-in AI,<br>
  a programmable toolkit, and a <b>HarmonyOS</b> ArkWeb HAP shell for MatePad Edge.
</p>

<p align="center">
  <a href="https://cloud.openpencil.dev/demo"><b>Try upstream online →</b></a> ·
  <a href="https://github.com/Zabovsky/open-pencil/releases">Fork releases</a> ·
  <a href="https://openpencil.dev">Documentation</a> ·
  <a href="./harmony/README.md">HarmonyOS</a> ·
  <a href="https://openpencil.dev/llms.txt">llms.txt</a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license"></a>
  <a href="https://github.com/Zabovsky/open-pencil"><img src="https://img.shields.io/badge/fork-Zabovsky%2Fopen--pencil-24292f?logo=github" alt="This fork"></a>
  <a href="https://github.com/open-pencil/open-pencil"><img src="https://img.shields.io/badge/upstream-open--pencil%2Fopen--pencil-6e7781?logo=github" alt="Upstream"></a>
  <a href="./harmony/README.md"><img src="https://img.shields.io/badge/HarmonyOS-MatePad%20Edge-red" alt="HarmonyOS"></a>
</p>

> **About this fork.** Upstream OpenPencil is developed at [open-pencil/open-pencil](https://github.com/open-pencil/open-pencil). This repository tracks that work and adds a HarmonyOS (ArkWeb) HAP shell for tablet / 2in1 devices such as MatePad Edge. Product docs, the hosted Cloud demo, and most releases remain on the upstream project unless noted here.

![OpenPencil](packages/docs/public/screenshot.png)

## Installation

**macOS (Homebrew)** — upstream cask:

```sh
brew install --cask openpencil
```

Or download from [upstream releases](https://github.com/open-pencil/open-pencil/releases/latest), use any [releases published on this fork](https://github.com/Zabovsky/open-pencil/releases), or [open the web app](https://cloud.openpencil.dev) — no install needed.

Requires macOS 13 or later with current Safari updates, Windows 10 or later, or Linux with WebKitGTK 2.40+; the web app needs Chrome 111, Edge 111, Firefox 128, or Safari 16.4 or later. See [system requirements](https://openpencil.dev/getting-started#system-requirements).

For **HarmonyOS** (MatePad Edge / tablet / 2in1), build and sideload the HAP — see [harmony/README.md](./harmony/README.md).

Official upstream builds may send one anonymous ping a day and share usage stats only if you agree. The [privacy page](https://openpencil.dev/overview/privacy) lists every field. Self-built apps and this fork’s local builds do not enable that telemetry by default.

## What this fork adds

- **HarmonyOS ArkWeb HAP** — packs the OpenPencil web build into an installable HAP for MatePad Edge (tablet / 2in1, PC mode). No Tauri OpenHarmony port; the editor stays the Vite browser app. Details in [harmony/README.md](./harmony/README.md).

Everything below is inherited from upstream OpenPencil unless this fork documents a difference.

## What it does

- **Opens `.fig`, `.pen`, and `.sketch` files** — read and write native Figma files, open supported pen.dev and Sketch documents, copy & paste nodes between apps
- **AI builds designs** — describe what you want in chat; bring your own key for major providers or any compatible endpoint
- **Fully programmable** — headless CLI, XPath queries, Figma Plugin API plus an `openpencil` API via `eval`, MCP server for AI agents, and desktop agent integrations
- **Lint, convert, and extract tokens** — inspect documents, lint naming/layout/accessibility, convert between formats, analyze colors/typography/spacing
- **Components and variants** — reusable components, component sets, local asset instances, variant switching
- **Working controls** — Reka UI behaviours (switch, slider, tabs, text field, …) previewed live on the canvas
- **Image vectorization** — convert image layers into editable vectors with Recraft or fal.ai
- **Design-to-code export** — JSX/Tailwind, token outputs, component-oriented workflows
- **Vue SDK for custom editors** — headless components and composables. [SDK docs →](https://openpencil.dev/programmable/sdk/)
- **Real-time collaboration** — peer-to-peer WebRTC rooms or Cloud documents
- **Optional Cloud** — self-hosted [OpenPencil Cloud](https://openpencil.dev/cloud/) or the [hosted service](https://cloud.openpencil.dev)
- **Auto layout & CSS Grid** — flex and grid via Taffy WASM
- **~20 MB desktop installers** — Tauri v2 for macOS, Windows, Linux; also runs in the browser as a PWA

## CLI

```sh
npm install -g @open-pencil/cli
# or: bun add -g @open-pencil/cli
```

### Inspect design files

```sh
openpencil tree design.fig
openpencil find design.pen --type TEXT
openpencil node design.fig --id 1:23
openpencil info design.fig
```

### Query with XPath

```sh
openpencil query design.fig "//FRAME[@width < 300]"
openpencil query design.fig "//SECTION//TEXT"
```

### Export, convert, and import

```sh
openpencil export design.fig                  # PNG
openpencil export design.fig -f jpg -s 2      # JPG at 2x
openpencil export design.fig -f tailwind-jsx  # Tailwind JSX
openpencil convert design.pen design.fig
openpencil import card.html --css card.css
```

### Lint and analyze

```sh
openpencil lint design.fig --preset strict
openpencil analyze colors design.fig
openpencil variables design.fig
```

Every command supports `--json`. See the [CLI reference](https://openpencil.dev/reference/cli).

## AI & MCP

Press <kbd>⌘</kbd><kbd>J</kbd> (<kbd>Ctrl</kbd><kbd>J</kbd> on Windows and Linux) for the built-in assistant (BYOK). Desktop coding agents and the MCP server are documented upstream: [Coding agents](https://openpencil.dev/programmable/coding-agents), [MCP server](https://openpencil.dev/developers/mcp-server).

```sh
npm install -g @open-pencil/mcp
claude mcp add --scope user open-pencil -- openpencil-mcp
```

## HarmonyOS (this fork)

```sh
bun install
bun run harmony:pack          # build web app → HAP rawfile
bun run harmony:install-hints # sideload / smoke checklist
```

Open the `harmony/` folder in DevEco Studio, sign locally, and run on the device. Full guide: [harmony/README.md](./harmony/README.md).

## Why

Figma is a closed platform that resists programmatic access. OpenPencil is the open-source alternative: MIT-licensed, local-first, reads `.fig` natively, and every operation is scriptable.

This fork keeps that mission and extends delivery to HarmonyOS tablets.

## Community

| | Upstream | This fork |
| --- | --- | --- |
| Chat | [Discord](https://discord.gg/4wXc9fuZfm) | — |
| Ideas / Q&A | [Discussions](https://github.com/open-pencil/open-pencil/discussions) | [Discussions](https://github.com/Zabovsky/open-pencil/discussions) |
| Bugs | [Issues](https://github.com/open-pencil/open-pencil/issues) | [Issues](https://github.com/Zabovsky/open-pencil/issues) |
| Security | [Private advisory](https://github.com/open-pencil/open-pencil/security/advisories/new) | [Private advisory](https://github.com/Zabovsky/open-pencil/security/advisories/new) |

Prefer upstream channels for core editor bugs that are not specific to this fork. Prefer this repository for HarmonyOS, packaging for MatePad Edge, and other fork-only work.

Upstream is independently funded: [Support OpenPencil on Ko-fi →](https://ko-fi.com/dannote)

## Contributing

```sh
bun install
bun run dev:portless   # Web editor at https://open-pencil.localhost
bun run tauri dev      # Desktop app (requires Rust)
bun run harmony:pack   # HarmonyOS HAP assets
```

- English: [CONTRIBUTING.md](CONTRIBUTING.md)
- Русский: [CONTRIBUTING.ru.md](CONTRIBUTING.ru.md)

[AGENTS.md](AGENTS.md) maps the repository. Desktop builds need [Rust](https://rustup.rs/) and [Tauri v2 prerequisites](https://v2.tauri.app/start/prerequisites/).

### Tech stack

| Layer         | Tech                                                            |
| ------------- | --------------------------------------------------------------- |
| Rendering     | Skia (CanvasKit WASM)                                           |
| Layout        | [Taffy](https://github.com/DioxusLabs/taffy) WASM (flex + grid) |
| UI            | Vue 3, Reka UI, Tailwind CSS 4                                  |
| File format   | Kiwi binary + Zstd + ZIP                                        |
| Collaboration | Trystero (WebRTC P2P) + Yjs (CRDT)                              |
| Desktop       | Tauri v2                                                        |
| HarmonyOS     | ArkWeb HAP (`harmony/`)                                         |
| AI/MCP        | Vercel AI SDK (BYOK), MCP SDK, Hono                             |

## Acknowledgments

OpenPencil was created by Danila Poyarkov and [contributors](https://github.com/open-pencil/open-pencil/graphs/contributors). This fork gratefully builds on that work.

Thanks to everyone who contributes code, translations, bug reports, and feedback — upstream or here.

## License

OpenPencil is licensed under the [MIT License](./LICENSE), except OpenPencil Cloud, which is licensed under the [Apache License 2.0](./LICENSES/Apache-2.0.txt). [`REUSE.toml`](./REUSE.toml) lists the exact paths.

- English (binding): [LICENSE](./LICENSE)
- Русский (справочный перевод): [LICENSE.ru.md](./LICENSE.ru.md)

Copyright (c) 2026 Danila Poyarkov and OpenPencil contributors.  
Copyright (c) 2026 contributors to this fork ([Zabovsky/open-pencil](https://github.com/Zabovsky/open-pencil)).

## Security

- English: [SECURITY.md](SECURITY.md)
- Русский: [SECURITY.ru.md](SECURITY.ru.md)
