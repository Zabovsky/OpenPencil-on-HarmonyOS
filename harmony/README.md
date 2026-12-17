# OpenPencil on HarmonyOS (MatePad Edge)

ArkWeb shell that runs the OpenPencil **web** build as an installable HAP. No Windows/Linux emulation and no Tauri OpenHarmony port.

After install the MatePad runs OpenPencil from packed assets inside the HAP. **No PC Vite and no `hdc rport` at runtime.** The PC is only needed to pack and sign.

## Requirements

| Tool | Why |
| --- | --- |
| [DevEco Studio](https://developer.huawei.com/consumer/en/deveco-studio/) + HarmonyOS SDK (API 18 / 5.1+) | Build and sign the HAP |
| [Bun](https://bun.sh) | Pack the web `dist/` into the HAP |
| Node.js 20+ on PATH | Vite/rolldown need `util.styleText` (DevEco’s bundled Node 18 is too old) |
| Rust (`wasm32-unknown-unknown`) + Python 3 | `html-engine.wasm` during `build:packages` |
| On Windows without MSVC: MinGW/`gcc` on PATH | Link host build scripts for the WASM crate |
| MatePad Edge (or tablet / 2in1) on HarmonyOS 5.1+ | Device types are `tablet` and `2in1` |
| Developer mode + USB or wireless debugging | Sideload / DevEco Run |

## Build and run (standalone HAP)

This is the default path. `AppSource.mode` stays `'local'`.

### 1. Pack the web app into the HAP

From the **repository root** (not `harmony/`):

```sh
bun install
bun run harmony:pack
```

On Windows you can double-click [`scripts/start-local-hap.bat`](scripts/start-local-hap.bat) instead — it wires Bun, Cargo, MinGW, and Node 20+, then runs the same pack.

`harmony:pack` runs `build:packages` + `vite build` (skips `lint`) and copies `dist/` into `entry/src/main/resources/rawfile/openpencil/` (gitignored). Local assets are served as `https://openpencil.local/` through `WebSchemeHandler`, so the production Vite `base: '/'` stays unchanged.

Skip rebuild when `dist/` is already current:

```sh
bun run harmony:pack -- --skip-build
```

### 2. Open and sign in DevEco

1. DevEco Studio → **File → Open** → select the `harmony/` folder.
2. **File → Project Structure → Signing Configs** → bind a debug profile to this device’s UUID (Automatically generate is fine).
3. Signing material lives only on your machine. DevEco may rewrite `build-profile.json5` with local cert paths and passwords — **do not commit that file after signing**. Restore the empty `signingConfigs` before a public push (`bun run harmony:check-layout` fails if secrets appear).

### 3. Run on the MatePad

1. Connect the tablet (USB or wireless debugging).
2. DevEco → select the device → **Run**.
3. Do **not** start Vite or `hdc rport` for this path.

Sideload without Run (path may vary):

```sh
hdc install entry/build/default/outputs/default/entry-default-signed.hap
```

Print the full sideload / smoke checklist:

```sh
bun run harmony:install-hints
```

Smoke on device: cold start with the PC off the network → open / edit / export → kill the process and reopen (storage).

## Updating the build on the tablet

Use this whenever the web app or packages change and you want a new standalone HAP.

1. Update the repo (`git pull`, or your own web/editor changes).
2. From the repository root:

   ```sh
   bun install
   bun run harmony:pack
   ```

   Or on Windows: `harmony/scripts/start-local-hap.bat`.
3. In DevEco (project still `harmony/`): **Run** again, or **Build → Build Hap(s)** and reinstall the signed HAP.
4. Confirm `AppSource.mode` is still `'local'` in [`entry/src/main/ets/common/AppSource.ets`](entry/src/main/ets/common/AppSource.ets).

Only ArkTS / HAP shell changes (no web rebuild): skip pack and rebuild the HAP in DevEco alone.

Release versioning: keep [`AppScope/app.json5`](AppScope/app.json5) `versionName` in sync with the root `package.json` version, and bump `versionCode` for each store/sideload install that must replace the previous build.

## Optional: LAN hot-reload (PC Vite)

For iterating on the web app with hot reload. The tablet stays on the network and tunnels to the PC.

1. Set `AppSource.mode = 'lan'` in `AppSource.ets` (restore `'local'` before a standalone HAP).
2. Keep `lanUrl = 'http://127.0.0.1:1420/'`.
3. On the PC: `harmony/scripts/start-lan-poc.bat`, or `bun run build:packages && bun run dev -- --host 127.0.0.1`.
4. With wireless/USB debugging connected: `hdc rport tcp:1420 tcp:1420` (or `bun run harmony:rport`).
5. DevEco → Run on the MatePad.

If the MatePad and PC are on different subnets, do **not** put the tablet’s LAN IP in `lanUrl` — use reverse port forward. HarmonyOS China builds often cannot reach `cloud.openpencil.dev`; optional `remote` mode is only for a quick ArkWeb POC after verifying that URL in Huawei Browser.

## Layout

| Path | Purpose |
| --- | --- |
| `entry/src/main/ets/pages/Index.ets` | Full-screen Web, reload UI, external links |
| `entry/src/main/ets/common/LocalAssetHandler.ets` | HTTPS interceptor → rawfile |
| `entry/src/main/ets/common/AppSource.ets` | `local` / `lan` / `remote` entry URL |
| `entry/src/main/resources/rawfile/openpencil/` | Packed `dist/` (gitignored contents) |
| `scripts/pack.ts` | `bun run harmony:pack` |
| `scripts/start-local-hap.bat` | Pack for standalone tablet (no Vite) |
| `scripts/start-lan-poc.bat` | Optional PC Vite + hdc rport |
| `scripts/check-layout.ts` | Tree sanity + rejects committed signing secrets |

## Limits

- Desktop Tauri features (native menus, credential store, MCP host processes) are not available.
- File System Access API may be missing; the web app falls back to download / file input.
- Service worker / PWA install is best-effort inside ArkWeb.
- AppGallery publishing is not covered; use a developer-signed sideload first.
- Local `.wasm` responses must use Content-Type `application/wasm` with no charset; `LocalAssetHandler` sets `setEncoding` only on text MIME types.

See [`AGENTS.md`](AGENTS.md) for contributor rules.
