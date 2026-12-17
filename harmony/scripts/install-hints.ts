/**
 * Prints the sideload / smoke checklist for MatePad Edge.
 * Does not sign or install (needs DevEco credentials and hdc on PATH).
 */
const steps = `
OpenPencil HarmonyOS — pack, sign, install, smoke

Build / first install
1. Install DevEco Studio + HarmonyOS SDK (API 18+ / device OS).
2. Enable developer mode on the MatePad Edge; connect USB or wireless debugging.
3. From the repository root (not harmony/):
     bun install
     bun run harmony:pack
   Or on Windows: harmony/scripts/start-local-hap.bat
4. DevEco: File → Open → harmony/
5. Signing: File → Project Structure → Signing Configs
   (debug profile bound to this device's UUID).
   Do not commit the rewritten build-profile.json5 (local cert paths / passwords).
6. AppSource.mode defaults to 'local' — Build Hap / Run on the tablet.
   Do not start Vite or hdc rport for this path.
7. Smoke on device (PC mode):
   [ ] Cold start from local assets (PC can be off the network)
   [ ] Open → edit → export
   [ ] Survive process kill via storage
8. Sideload (if not using Run):
   hdc install entry/build/default/outputs/default/entry-default-signed.hap
   (path may vary; use the signed artifact DevEco reports)

Updating the HAP after web changes
1. bun install && bun run harmony:pack   (or start-local-hap.bat)
2. DevEco → Run / Build Hap again
3. Keep AppSource.mode = 'local'

Optional — LAN hot-reload with PC Vite
1. Set AppSource.mode = 'lan' (restore 'local' before a standalone HAP)
2. harmony/scripts/start-lan-poc.bat (or bun run dev -- --host 127.0.0.1 + hdc rport)
3. lanUrl stays http://127.0.0.1:1420/

Optional — remote ArkWeb POC
1. Set AppSource.mode = 'remote'
2. Verify https://cloud.openpencil.dev in Huawei Browser first
`.trim()

console.log(steps)
