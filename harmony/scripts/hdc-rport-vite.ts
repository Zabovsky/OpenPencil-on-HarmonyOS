/**
 * Reverse-forward tablet :1420 → PC Vite :1420 over the current hdc session
 * (USB or wireless debugging). Print usage if hdc is missing.
 */
import { spawnSync } from 'node:child_process'

const result = spawnSync('hdc', ['rport', 'tcp:1420', 'tcp:1420'], {
  encoding: 'utf8',
  shell: true
})

if (result.error) {
  console.error('hdc not found on PATH. Open a DevEco terminal, or add the SDK toolchains folder.')
  console.error('Then run: hdc rport tcp:1420 tcp:1420')
  process.exit(1)
}

process.stdout.write(result.stdout ?? '')
process.stderr.write(result.stderr ?? '')
if (result.status !== 0) {
  console.error('hdc rport failed. Is the MatePad connected (wireless debug / USB)?')
  console.error('Check: hdc list targets')
  process.exit(result.status ?? 1)
}

console.log('OK — on the tablet, http://127.0.0.1:1420/ now reaches Vite on this PC.')
console.log('Keep `bun run dev` running, then Run the HAP from DevEco.')
