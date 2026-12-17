/**
 * Build the OpenPencil web app and copy dist/ into the HarmonyOS rawfile tree
 * so ArkWeb can serve it at https://openpencil.local/
 *
 * Usage (repo root): bun run harmony:pack
 * Skip rebuild: bun run harmony:pack -- --skip-build
 *
 * Packs with `build:packages` + `vite build` (no `lint`). Full `bun run build`
 * also lints; oxlint JS plugins need Node strip-types and are unrelated to the HAP.
 *
 * On Windows, prepends:
 * - harmony/scripts/bin (bunx --bun shim) so tsdown does not run under Node
 * - ~/.bun/bin so fork-release finds bun.exe
 * - a Node 20+ directory ahead of DevEco Studio's bundled Node 18 (Vite/rolldown
 *   need util.styleText; DevEco's node is often earlier on PATH)
 */
import { access, cp, mkdir, readdir, rm, stat, writeFile } from 'node:fs/promises'
import { delimiter, dirname, join, resolve } from 'node:path'
import { spawn, spawnSync } from 'node:child_process'
import { homedir } from 'node:os'
import { fileURLToPath } from 'node:url'
import { env } from 'node:process'

const scriptDir = fileURLToPath(new URL('.', import.meta.url))
const harmonyRoot = resolve(scriptDir, '..')
const repoRoot = resolve(harmonyRoot, '..')
const distDir = join(repoRoot, 'dist')
const rawfileDir = join(
  harmonyRoot,
  'entry/src/main/resources/rawfile/openpencil'
)
const shimDir = join(scriptDir, 'bin')
const MIN_NODE_MAJOR = 20
const STRIP_TYPES_FLAG = '--experimental-strip-types'

function hasFlag(name: string): boolean {
  return process.argv.includes(name)
}

async function pathExists(path: string): Promise<boolean> {
  try {
    await access(path)
    return true
  } catch {
    return false
  }
}

function nodeMajorVersion(nodeExe: string): number | null {
  const result = spawnSync(nodeExe, ['-p', 'process.versions.node'], {
    encoding: 'utf8',
    windowsHide: true
  })
  if (result.status !== 0) return null
  const major = Number.parseInt((result.stdout ?? '').trim().split('.')[0] ?? '', 10)
  return Number.isFinite(major) ? major : null
}

function isDevEcoNodeDir(dir: string): boolean {
  const normalized = dir.replaceAll('\\', '/').toLowerCase()
  return normalized.includes('/huawei/deveco') && normalized.includes('/tools/node')
}

/** Prefer Node 20+; DevEco Studio ships Node 18 which breaks Vite/rolldown. */
async function resolveModernNodeDir(): Promise<string | null> {
  const home = homedir()
  const candidates = [
    join(env.ProgramFiles ?? 'C:\\Program Files', 'nodejs', 'node.exe'),
    join(env['ProgramFiles(x86)'] ?? 'C:\\Program Files (x86)', 'nodejs', 'node.exe'),
    join(home, '.local', 'share', 'fnm', 'current', 'node.exe'),
    'node'
  ]
  for (const candidate of candidates) {
    if (candidate !== 'node' && !(await pathExists(candidate))) continue
    const major = nodeMajorVersion(candidate)
    if (major !== null && major >= MIN_NODE_MAJOR) {
      return candidate === 'node' ? null : dirname(candidate)
    }
  }
  return null
}

function demoteDevEcoNode(pathValue: string): string {
  const parts = pathValue.split(delimiter).filter((part) => part.length > 0)
  const kept: string[] = []
  const demoted: string[] = []
  for (const part of parts) {
    if (isDevEcoNodeDir(part)) demoted.push(part)
    else kept.push(part)
  }
  return [...kept, ...demoted].join(delimiter)
}

function withStripTypes(nodeOptions: string | undefined): string {
  if (!nodeOptions || nodeOptions.trim().length === 0) return STRIP_TYPES_FLAG
  if (nodeOptions.includes(STRIP_TYPES_FLAG)) return nodeOptions
  return `${nodeOptions} ${STRIP_TYPES_FLAG}`
}

/** Same PATH prep as start-local-hap.bat / start-lan-poc.bat, plus modern Node. */
async function buildEnv(): Promise<{ env: NodeJS.ProcessEnv; notes: string[] }> {
  const home = homedir()
  const notes: string[] = []
  const prefixes: string[] = [shimDir]
  const bunBin = join(home, '.bun', 'bin')
  const localBunBin = join(env.LOCALAPPDATA ?? join(home, 'AppData', 'Local'), 'bun', 'bin')
  const cargoBin = join(home, '.cargo', 'bin')
  const nodeModulesBin = join(repoRoot, 'node_modules', '.bin')
  for (const dir of [bunBin, localBunBin, cargoBin]) {
    if (await pathExists(dir)) {
      prefixes.push(dir)
    }
  }

  const nodeDir = await resolveModernNodeDir()
  if (nodeDir) {
    prefixes.push(nodeDir)
    notes.push(`Node >=${MIN_NODE_MAJOR} from ${nodeDir} prepended (ahead of DevEco Node 18)`)
  } else {
    notes.push(
      `warning: no Node >=${MIN_NODE_MAJOR} found; Vite may fail if DevEco Node 18 is first on PATH`
    )
  }

  if (await pathExists(nodeModulesBin)) {
    prefixes.push(nodeModulesBin)
  }

  const pathValue = demoteDevEcoNode([...prefixes, env.PATH ?? ''].join(delimiter))
  return {
    env: {
      ...env,
      PATH: pathValue,
      // Oxlint JS plugins import .ts; Node 22 needs this (CI uses newer Node).
      NODE_OPTIONS: withStripTypes(env.NODE_OPTIONS)
    },
    notes
  }
}

async function resolveBunExecutable(): Promise<string> {
  const home = homedir()
  const candidates = [
    join(home, '.bun', 'bin', 'bun.exe'),
    join(home, '.bun', 'bin', 'bun'),
    join(env.LOCALAPPDATA ?? join(home, 'AppData', 'Local'), 'bun', 'bin', 'bun.exe')
  ]
  for (const candidate of candidates) {
    if (await pathExists(candidate)) {
      return candidate
    }
  }
  return 'bun'
}

async function run(
  command: string,
  args: string[],
  cwd: string,
  childEnv: NodeJS.ProcessEnv
): Promise<void> {
  await new Promise<void>((resolvePromise, reject) => {
    const child = spawn(command, args, {
      cwd,
      stdio: 'inherit',
      shell: true,
      env: childEnv
    })
    child.on('error', reject)
    child.on('exit', (code) => {
      if (code === 0) resolvePromise()
      else reject(new Error(`${command} ${args.join(' ')} exited with ${code}`))
    })
  })
}

/** Packages + Vite app bundle only — skip lint (not needed to pack the HAP). */
async function buildWebApp(
  bun: string,
  childEnv: NodeJS.ProcessEnv
): Promise<void> {
  console.log('[harmony:pack] bun run build:packages')
  await run(bun, ['run', 'build:packages'], repoRoot, childEnv)
  console.log('[harmony:pack] vite build --configLoader runner (skipping lint)')
  await run('vite', ['build', '--configLoader', 'runner'], repoRoot, childEnv)
}

async function assertDistReady(): Promise<void> {
  const index = join(distDir, 'index.html')
  try {
    await stat(index)
  } catch {
    throw new Error(
      `Missing ${index}. Run a full web build first, or omit --skip-build.`
    )
  }
}

async function assertRawfileReady(): Promise<void> {
  const index = join(rawfileDir, 'index.html')
  try {
    await stat(index)
  } catch {
    throw new Error(
      `Missing ${index} after copy. Pack failed — rawfile is not ready for a local HAP.`
    )
  }
}

async function copyDist(): Promise<number> {
  await rm(rawfileDir, { recursive: true, force: true })
  await mkdir(rawfileDir, { recursive: true })
  await cp(distDir, rawfileDir, { recursive: true })
  // Keep SPA deep links working when the scheme handler falls back.
  const marker = join(rawfileDir, '.openpencil-pack.json')
  await writeFile(
    marker,
    `${JSON.stringify({ packedAt: new Date().toISOString(), source: 'dist' }, null, 2)}\n`
  )
  // Preserve the git placeholder so an unpacked tree stays valid for check-layout.
  await writeFile(join(rawfileDir, '.gitkeep'), '')
  const entries = await readdir(rawfileDir)
  return entries.length
}

async function main(): Promise<void> {
  if (!hasFlag('--skip-build')) {
    const { env: childEnv, notes } = await buildEnv()
    const bun = await resolveBunExecutable()
    console.log('[harmony:pack] building web app for HAP (packages + vite, no lint)…')
    console.log(`[harmony:pack] bun=${bun}`)
    console.log(`[harmony:pack] bunx shim=${shimDir} prepended to PATH`)
    for (const note of notes) {
      console.log(`[harmony:pack] ${note}`)
    }
    await buildWebApp(bun, childEnv)
  } else {
    console.log('[harmony:pack] skipping build (--skip-build)')
  }

  await assertDistReady()
  const count = await copyDist()
  await assertRawfileReady()
  console.log(`[harmony:pack] copied dist → ${rawfileDir} (${count} top-level entries)`)
  console.log('[harmony:pack] AppSource.mode defaults to "local" — tablet needs no PC Vite at runtime.')
  console.log('[harmony:pack] Next: open harmony/ in DevEco Studio → Run on the MatePad.')
  console.log('[harmony:pack] Do not start Vite or hdc rport for this path.')
}

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : error)
  process.exit(1)
})
