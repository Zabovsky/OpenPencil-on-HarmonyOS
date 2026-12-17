/**
 * Sanity-check that the HarmonyOS shell tree is complete (no DevEco required)
 * and that build-profile.json5 has no local signing secrets.
 *
 * Usage: bun run harmony:check-layout
 * Optional: bun run harmony:check-layout -- --require-packed
 *   (also requires rawfile from `bun run harmony:pack`)
 */
import { access, constants, readFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const harmonyRoot = resolve(fileURLToPath(new URL('.', import.meta.url)), '..')
const requirePacked = process.argv.includes('--require-packed')

const required = [
  'AppScope/app.json5',
  'build-profile.json5',
  'entry/src/main/module.json5',
  'entry/src/main/ets/common/AppSource.ets',
  'entry/src/main/ets/common/LocalAssetHandler.ets',
  'entry/src/main/ets/entryability/EntryAbility.ets',
  'entry/src/main/ets/pages/Index.ets',
  'entry/src/main/resources/rawfile/openpencil/.gitkeep',
  'AGENTS.md',
  'README.md'
]

const packedRequired = [
  'entry/src/main/resources/rawfile/openpencil/index.html',
  'entry/src/main/resources/rawfile/openpencil/.openpencil-pack.json'
]

/** Patterns that mean DevEco local signing was committed — reject for public repos. */
const signingSecretPatterns: { label: string; pattern: RegExp }[] = [
  { label: 'keyPassword', pattern: /"keyPassword"\s*:/ },
  { label: 'storePassword', pattern: /"storePassword"\s*:/ },
  { label: 'storeFile', pattern: /"storeFile"\s*:/ },
  { label: 'certpath', pattern: /"certpath"\s*:/ },
  { label: 'profile path', pattern: /"profile"\s*:\s*"[^"]*[\\/]/ },
  { label: 'user home path', pattern: /Users[\\/]/i },
  { label: '.ohos/config', pattern: /\.ohos[\\/]config/i }
]

async function pathExists(rel: string): Promise<boolean> {
  try {
    await access(join(harmonyRoot, rel), constants.F_OK)
    return true
  } catch {
    return false
  }
}

async function assertNoSigningSecrets(): Promise<string[]> {
  const text = await readFile(join(harmonyRoot, 'build-profile.json5'), 'utf8')
  const hits: string[] = []
  for (const { label, pattern } of signingSecretPatterns) {
    if (pattern.test(text)) {
      hits.push(label)
    }
  }
  return hits
}

async function main(): Promise<void> {
  const missing: string[] = []
  for (const rel of required) {
    if (!(await pathExists(rel))) {
      missing.push(rel)
    }
  }

  if (requirePacked) {
    for (const rel of packedRequired) {
      if (!(await pathExists(rel))) {
        missing.push(`${rel} (pass --require-packed only after bun run harmony:pack)`)
      }
    }
  }

  const secretHits = await assertNoSigningSecrets()
  if (secretHits.length > 0) {
    console.error(
      '[harmony:check-layout] build-profile.json5 must not contain local signing material:\n' +
        secretHits.map((h) => `  - ${h}`).join('\n') +
        '\nRestore empty signingConfigs[] before committing (see harmony/README.md).'
    )
    process.exit(1)
  }

  if (missing.length > 0) {
    console.error('[harmony:check-layout] missing:\n' + missing.map((m) => `  - ${m}`).join('\n'))
    process.exit(1)
  }

  const packedNote = requirePacked ? ', packed rawfile ok' : ''
  console.log(
    `[harmony:check-layout] ok (${required.length} paths under ${harmonyRoot}${packedNote}; signingConfigs clean)`
  )
}

main()
