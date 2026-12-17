# HarmonyOS shell (MatePad Edge / PC mode)

ArkTS Stage-model HAP that hosts the OpenPencil web build in ArkWeb. Not a Tauri port: the editor stays the Vite browser app (`IS_TAURI` false). Sideload with a developer certificate; AppGallery is out of scope here.

## Layout

| Path | Role |
| --- | --- |
| `AppScope/` | Bundle id, app label, layered icon |
| `entry/src/main/ets/` | Ability, Index Web shell, local asset scheme handler |
| `entry/src/main/resources/rawfile/openpencil/` | Packed Vite `dist/` (generated; not committed) |
| `scripts/pack.ts` | Builds the web app and copies `dist/` into rawfile |
| `scripts/start-local-hap.bat` | Pack for standalone tablet (default path) |
| `scripts/start-lan-poc.bat` | Optional LAN Vite + hdc rport hot-reload |

## Rules

- Keep device types `tablet` and `2in1` so MatePad Edge PC mode can install the HAP.
- Default `AppSource.mode` is `local`: load packaged assets through the virtual host `https://openpencil.local/` and `WebSchemeHandler`; do not change the app's production Vite `base` for other platforms.
- Prefer `lan` only for hot-reload with PC Vite (`start-lan-poc.bat` / `hdc rport`); prefer `remote` (`https://cloud.openpencil.dev`) only for on-device ArkWeb POC (`AppSource.mode` in `ets/common/AppSource.ets`).
- Do not set Tauri globals or invent native MCP/agent hosts in this shell.
- Open external `http(s)` / `mailto` with the system browser; keep file open/save on the web path until a picker bridge is added on purpose.
- After changing the web app, run `bun run harmony:pack` (or `start-local-hap.bat`) before building the HAP in DevEco. Pack builds packages + Vite only (no lint).
- Never commit DevEco signing material: cert/profile/store paths, `keyPassword`, or `storePassword` in `build-profile.json5`. Keep `signingConfigs` empty in git; configure signing only on the local machine (`bun run harmony:check-layout`).
- `bun run harmony:check-layout` verifies the shell tree without DevEco and rejects committed signing secrets; `bun run harmony:install-hints` prints sideload and smoke steps. Packed rawfile is required only at HAP build time, not for the layout check.
