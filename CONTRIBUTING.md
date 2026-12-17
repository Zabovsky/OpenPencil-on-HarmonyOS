# Contributing

<p align="right">
  <a href="./CONTRIBUTING.md"><b>English</b></a> ·
  <a href="./CONTRIBUTING.ru.md">Русский</a>
</p>

This repository is a **community fork** of [open-pencil/open-pencil](https://github.com/open-pencil/open-pencil). It tracks upstream and adds a HarmonyOS ArkWeb HAP shell (`harmony/`).

- **Fork-only work** (HarmonyOS, MatePad Edge packaging, fork docs): open issues and pull requests **here** — [Zabovsky/open-pencil](https://github.com/Zabovsky/open-pencil).
- **Core editor fixes and features** that belong in OpenPencil itself: prefer contributing **upstream** so everyone benefits. You can still discuss them here first.
- Questions about this fork: [Discussions](https://github.com/Zabovsky/open-pencil/discussions) or [Issues](https://github.com/Zabovsky/open-pencil/issues).
- Upstream community: [Discussions](https://github.com/open-pencil/open-pencil/discussions) and [Discord](https://discord.gg/4wXc9fuZfm).
- Security: report privately — see [SECURITY.md](./SECURITY.md). Do not open a public issue or PR for vulnerabilities.

## Where the rules live

- `CONTRIBUTING.md` (this file): setup, pull requests, validation, commits for **this fork**.
- [`AGENTS.md`](./AGENTS.md): repository map and cross-cutting conventions; read the guide on every path you change.
- [`harmony/AGENTS.md`](./harmony/AGENTS.md) and [`harmony/README.md`](./harmony/README.md): HarmonyOS shell rules and build steps.
- Upstream process docs remain useful background: [open-pencil CONTRIBUTING](https://github.com/open-pencil/open-pencil/blob/master/CONTRIBUTING.md), [`packages/docs/development/`](packages/docs/development/).

## Setup

```sh
git clone https://github.com/Zabovsky/open-pencil.git
cd open-pencil
bun install
bun run build:packages
bun run dev:portless  # Web editor at https://open-pencil.localhost
bun run dev           # Fixed http://localhost:1420 for Playwright, Tauri, and Dev Containers
bun run tauri dev     # Desktop app (requires Rust)
```

Optional remote for syncing with upstream:

```sh
git remote add upstream https://github.com/open-pencil/open-pencil.git
git fetch upstream
```

The first Portless run creates and trusts a local HTTPS certificate. Linked Git worktrees receive branch-prefixed URLs. Run `bunx portless doctor` if routing or certificate trust fails.

The repository also works in any [Dev Container](https://containers.dev/)-compatible tool: the container pins Bun, installs dependencies, and forwards port 1420; start with `bun run dev`. Native Tauri development needs [Rust](https://rustup.rs/) and the [Tauri v2 prerequisites](https://v2.tauri.app/start/prerequisites/) on the host.

### HarmonyOS

```sh
bun run harmony:pack          # build packages + Vite, copy dist/ into HAP rawfile
bun run harmony:check-layout  # verify shell tree; reject committed signing secrets
bun run harmony:install-hints # sideload and smoke checklist
```

Open `harmony/` in DevEco Studio, configure signing **only on your machine**, and never commit cert paths or passwords. Details: [harmony/README.md](./harmony/README.md).

## Making a change

- Before adding a helper, type, component, or test utility, inspect the owning folder and reuse established mechanisms.
- Keep package boundaries and public exports intact. Keep pull requests focused.
- For user-facing changes that should appear in release notes, follow `changes/README.md` and `AGENTS.md` (Documentation and changelog).
- Tests follow [testing architecture](packages/docs/development/testing.md) and `tests/AGENTS.md`.
- The `.fig` fixtures in `tests/fixtures/` and fonts in `tests/fixtures/fonts/` are Git LFS.

## Quality checks

Run these before submitting a PR to this fork:

```sh
bun run check        # lint, type, architecture, docs, package, duplication, tooling
bun run format       # oxfmt with import sorting
bun run test:unit    # bun:test engine/unit suite
bun run test         # Playwright browser E2E and visual regression
```

For HarmonyOS-only packaging changes, at least run `bun run harmony:check-layout` and pack once with `bun run harmony:pack` when the web app or shell changed.

## Pull requests

Pull requests must be reviewable without guessing intent.

### PR title

- Write the title in English (Russian discussion in the body is fine when helpful).
- Be specific; avoid vague titles such as `fix`, `update`, or `WIP`.
- Use Conventional Commits, for example `feat(harmony): pack Vite dist into HAP rawfile` or `docs: clarify fork security contacts`.

### PR body

- State the problem, why it matters, and the outcome.
- Note whether the change is **fork-only** or intended for **upstream** later.
- Document commands you ran (`bun run check`, targeted tests, `harmony:pack`, …) and results.
- If an LLM materially helped, name the models you know; otherwise write `None`.
- Keep identifiers, paths, and logs in their original form.

### Reviews

- Answer each review thread with the fixing commit or a clear disagreement.
- Prefer existing abstractions; cite repository rules or nearby analogues.
- For HarmonyOS changes, confirm packing, sideload, and that no signing secrets were committed.

## Licensing

A contribution is licensed under the license of the files it changes, as [`REUSE.toml`](./REUSE.toml) maps them: MIT for most of the repository, and Apache-2.0 for OpenPencil Cloud. See [LICENSE](./LICENSE) and the Russian informational translation [LICENSE.ru.md](./LICENSE.ru.md).

## Commits

### Attribution

AI-assisted contributions are welcome. Credit human collaborators in authorship and `Co-authored-by` trailers; do not add AI assistants as co-authors. Disclose AI assistance in the PR instead.

### Commit messages

Use `type(optional-scope): short description`, for example `fix(harmony): restore empty signingConfigs`.

Allowed types include `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `ci`, and `chore`. Keep subjects short, imperative, and without a trailing period. Product names keep their casing (HarmonyOS, MCP, CLI, `.fig`, …).

```sh
bun run check:commits --last
bun run check:commits --from origin/master --to HEAD --verbose
```
