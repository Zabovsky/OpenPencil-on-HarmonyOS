/**
 * Where the ArkWeb shell loads OpenPencil from.
 *
 * - `local` (default): packed Vite dist under rawfile (https://openpencil.local/).
 *   Tablet runs standalone after HAP install — no PC Vite at runtime.
 * - `lan`: Vite on the PC for hot-reload. Prefer http://127.0.0.1:1420/ with
 *   `hdc rport tcp:1420 tcp:1420` (or `harmony/scripts/start-lan-poc.bat`).
 * - `remote`: https://cloud.openpencil.dev
 */
export type AppSourceMode = 'lan' | 'remote' | 'local'

export class AppSource {
  static readonly mode: AppSourceMode = 'local'

  /**
   * Through hdc reverse port forward, the tablet's loopback reaches the PC Vite:
   *   hdc rport tcp:1420 tcp:1420
   * Keep 127.0.0.1 here — do not put the tablet's LAN IP in this URL.
   */
  static readonly lanUrl: string = 'http://127.0.0.1:1420/'

  static readonly remoteUrl: string = 'https://cloud.openpencil.dev/'
  static readonly localOrigin: string = 'https://openpencil.local'
  static readonly localEntry: string = `${AppSource.localOrigin}/`
  static readonly rawfileRoot: string = 'openpencil'

  static entryUrl(): string {
    if (AppSource.mode === 'local') {
      return AppSource.localEntry
    }
    if (AppSource.mode === 'lan') {
      return AppSource.lanUrl
    }
    return AppSource.remoteUrl
  }

  static isLocalHost(host: string): boolean {
    return host === 'openpencil.local'
  }

  static allowsCleartext(): boolean {
    return AppSource.mode === 'lan'
  }
}
