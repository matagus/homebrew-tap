# matagus/homebrew-tap

Homebrew tap for [`matagus/shelve`](https://github.com/matagus/shelve) and
[`matagus/rappel`](https://github.com/matagus/rappel).

## Install

```bash
brew tap matagus/tap
brew install shelve   # CSV pretty-printer (CLI)
brew install rappel   # GTK app to search coding agent sessions (macOS GUI)
```

## Upgrade

```bash
brew upgrade shelve
brew upgrade rappel
```

## What's in here

| Formula | Description |
| --- | --- |
| [`shelve`](Formula/shelve.rb) | Pretty-print CSV files grouped by a column. |
| [`rappel`](Formula/rappel.rb) | GTK app to search coding agent sessions and read the model's replies. |

## How updates stay current

`.github/workflows/update-formula.yml` runs on a `repository_dispatch`
(`event_type: release`) from an upstream release workflow. The payload carries
`version` and `repo` (`matagus/shelve` or `matagus/rappel`; omitted `repo`
defaults to shelve for backwards compatibility). It rewrites the formula's
`url` and `sha256` for the new tag, opens a pull request, and auto-merges it
when `brew style` and `brew audit --strict` pass. Publishing a release upstream
is all that is required; no manual formula editing.

`.github/workflows/bottles.yml` builds macOS bottles (Apple Silicon + Intel)
for the same dispatch and uploads them to the upstream GitHub release, then
opens a PR patching the formula's `bottle do` block. It needs a
`HOMEBREW_TAP_TOKEN` secret on this repo with Contents read/write on the tap
and the upstream repos; without it the job skips and installs fall back to
source builds.

Both workflows also accept `workflow_dispatch` for manual bumps/bottles.

## Formula conventions

Formulas build from the tagged source archive with `cargo install`, so the Rust
toolchain is a build-time dependency only. GUI formulas like `rappel` declare
their GTK stack (`gtk4`, `libadwaita`) as runtime dependencies. Run `brew style`
locally before opening a change to this tap.