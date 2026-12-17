# Security Policy

<p align="right">
  <a href="./SECURITY.md"><b>English</b></a> ·
  <a href="./SECURITY.ru.md">Русский</a>
</p>

## Reporting a Vulnerability

Please do not report security vulnerabilities through public GitHub issues or pull requests.

### This fork ([Zabovsky/open-pencil](https://github.com/Zabovsky/open-pencil))

If the issue is in this fork’s changes — especially the HarmonyOS ArkWeb HAP shell (`harmony/`), packing scripts, or fork-specific packaging — report it privately with a GitHub Security Advisory here:

https://github.com/Zabovsky/open-pencil/security/advisories/new

### Upstream ([open-pencil/open-pencil](https://github.com/open-pencil/open-pencil))

If the issue is in shared OpenPencil code (editor, Core, CLI, MCP, Cloud contracts, etc.) and is not specific to this fork, prefer reporting upstream so the whole project can be fixed:

https://github.com/open-pencil/open-pencil/security/advisories/new

When unsure, report to **this fork**; we can help route the report.

Please include as much detail as possible:

- Affected version, tag, or commit
- Reproduction steps
- Proof of concept, if available
- Expected impact
- Whether the issue is already public
- Whether you believe it is fork-only or also affects upstream

We will investigate privately before discussing details in public. If the report is confirmed, we will coordinate a fix and credit the reporter unless they prefer not to be named.

## Disclosure

Please give a reasonable opportunity to investigate and release a fix before publishing details publicly.

## Scope notes for this fork

- The HarmonyOS shell hosts the **web** build in ArkWeb. Treat local asset serving (`https://openpencil.local/`), scheme handlers, and sideload signing material as security-sensitive.
- Never commit DevEco signing configs with certificate paths, `keyPassword`, or `storePassword`. `bun run harmony:check-layout` rejects committed signing secrets.
- Official upstream releases may differ from self-built or fork builds; say which binary or build path you used.

## MCP server

The MCP HTTP transport (`openpencil-mcp-http`) binds to `127.0.0.1` by default with `eval` disabled, CORS disabled, and file access restricted to the working directory. See [MCP docs](https://openpencil.dev/reference/mcp-tools) for configuration.

These restrictions bind a client that connects to `/mcp` with the client token (`clientToken` in the discovery file). The server's own token (`authToken`) belongs to the app, the CLI, and the stdio transport: it also opens `/rpc` and `/files`, which they do not limit.

The stdio transport (`openpencil-mcp`) is intended for local use only and does not apply these restrictions.
