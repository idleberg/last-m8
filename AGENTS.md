## Commands

Tools and tasks come from `mise.toml`; run `mise install` once, which also installs the hk Git hooks.

| Task              | What it does                             |
| ----------------- | ---------------------------------------- |
| `mise run build`  | Release build into `build/`              |
| `mise run test`   | Unit tests (`xcodebuild test`)           |
| `mise run lint`   | SwiftLint, strict                        |
| `mise run format` | swift-format in place                    |
| `mise run checks` | Lint, format check and tests, as CI runs |

The Last.fm API key and secret go in `Config/Secrets.xcconfig` (copy `Config/Secrets.example.xcconfig`). It is gitignored; without it the app builds but can't connect.

## Commits

Subjects follow [Conventional Commits](https://www.conventionalcommits.org), lowercase and without a scope: `feat: connect to Last.fm through the browser`.

## Domain docs

`GLOSSARY.md` names things; use its terms in code, UI and docs. Decisions live in `docs/adr/`, work items in `docs/tickets/` (one file each, with its blockers). When a ticket's work is complete, set its **Status** to `done` and tick its criteria. Add an ADR when a decision is hard to reverse or would surprise a reader.

## Coding standards

Read [CODING_STANDARDS.md](CODING_STANDARDS.md) before writing or editing code or Markdown.
