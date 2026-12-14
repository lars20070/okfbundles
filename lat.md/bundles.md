# Bundles

The `okf/` directory holds OKF v0.2 and v0.3 bundles, each a self-contained wiki inside a zip archive. This page describes the format the repo infrastructure expects, not the content of any one bundle.

## Bundle format

A bundle is a single root directory of markdown files, zipped as `okf/<Name>.okf.zip`. The rules below are enforced by [[checks]] unless marked as convention.

The root directory holds `index.md`, whose frontmatter declares `okf_version` as `"0.2"` or `"0.3"`. Every other non-reserved `.md` file needs frontmatter with a non-empty `type`. `index.md` and `log.md` are reserved and carry no frontmatter apart from that root declaration.

### Enforced rules

The scripts and `okfctl` together enforce the archive shape, the version declaration and OKF conformance; see [[checks#Bundle archive checks]] for the exact order.

- `okf/` contains only `*.okf.zip` files (macOS metadata is ignored).
- The archive unzips cleanly and holds exactly one top-level entry, a directory of any name.
- That directory has no `.okflintrc.json` directly beneath it; [[scripts/check-okf.sh]] does not look deeper.
- The root `index.md` exists and contains the exact line `okf_version: "0.2"` or `okf_version: "0.3"`. Other values, unquoted values, trailing comments and a missing declaration fail.
- `okfctl validate --no-ignore` passes, so frontmatter and reserved-file rules meet the OKF conformance floor. Link validity is not part of that floor; see [[checks#Check coverage limits]].

### Conventions

No script checks these habits and rules, so a new bundle may differ without failing CI. Most are visible in the existing bundles.

- The root directory inside each archive is named `okf`.
- Each bundle carries a `log.md` of dated changes, newest first, with ISO 8601 dates.
- Internal links are bundle-absolute (for example `/topic/`), and directories carry their own `index.md`.
- New bundles declare v0.3; existing v0.2 bundles stay as they are and are not upgraded.
- OKF v0.3 resolves a link or path without a leading `/` from the directory of its own file, and a leading `/` selects the bundle root. Bundle-absolute links work under both versions.
- Legacy v0.1 `timestamp` fields and `# Citations` sections remain in some bundles because v0.2 still accepts them.
- The repo-wide ban on `.okflintrc.json` (the retired `okf-lint` config) is stated in [[AGENTS.md]]; the script enforces only the root-level case.
