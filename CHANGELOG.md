# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-14

### Added

- Bundles may declare OKF v0.3. `make check-okf` accepts the exact line
  `okf_version: "0.2"` or `okf_version: "0.3"` in the bundle-root `index.md`,
  with nothing after the closing quote, and reports the declared version in
  its success line. An unknown value fails with a message naming it; a
  missing, unquoted or commented line fails with a message showing the
  accepted lines. Existing v0.2 bundles are not upgraded.
- A `lat.md/` knowledge graph documents the repo's infrastructure: the
  architecture, bundle format rules, the check scripts, the release workflow,
  CI and the agent tooling.
- `make check-lat` runs `lat check` on the graph, and a `check-lat` CI job
  runs it with `lat.md` 0.13.14. The CI path filters now also cover `lat.md/`
  and the tracked config files it links to.
- `lat init` agent integration for Claude Code and Cursor: hooks that run
  `lat check` when an agent finishes, the `lat-md` authoring skill, Cursor
  rules, and a `lat` MCP server entry. The server is not enabled in
  `.claude/settings.json`.

### Changed

- `okfctl` is pinned at v0.15.1 (was v0.4.0), which targets
  [OKF v0.3](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md).
  The five existing bundles still pass `okfctl validate --no-ignore`.
- CI installs `okfctl` with Go 1.26.12 (was 1.26.8), the minimum that
  `okfctl` v0.15.1 requires.
- `README.md` and `AGENTS.md` point to the OKF repository at
  `open-knowledge-format/open-knowledge-format`, say that new bundles target
  v0.3, explain how v0.3 resolves links and paths, and describe the new
  checks. `AGENTS.md` carries the generated lat instruction block.
- `.gitignore` ignores lat's search cache and build output, and `.cspell.json`
  has the new project words.

## [0.1.0] - 2026-09-29

### Added

- Bundle `GoogleStyleGuide`: the Google developer documentation style guide.
- Bundle `GoogleStyleGuide-abridged`: a condensed edition of the Google
  developer documentation style guide. Its directory listings use
  bundle-absolute links.
- Bundle `TheHoundOfTheBaskervilles`: a wiki of *The Hound of the
  Baskervilles* covering its stories, characters, locations, events, factions,
  items, arcs, relationships and open questions.
- Bundle `TheIliadTheOdyssey`: a wiki of Homer's *Iliad* and *Odyssey* in
  Pope's translation, covering characters, locations, factions, items, events,
  rules, open questions and interpretive decisions.
- Bundle `TheRestIsHistory`: an episode guide to *The Rest Is History*
  podcast, with 713 episodes grouped into 16 historical topics.
- `make check-okf` now requires the bundle-root `index.md` to declare
  `okf_version: "0.2"` in its frontmatter. `okfctl validate` treats the
  declaration as optional, so the check script enforces it.
- Release workflow: pushing a `vX.Y.Z` tag reruns CI and creates a GitHub
  Release whose notes are the matching `CHANGELOG.md` section.
- `make check-version`, run in CI, requires `VERSION` to match the topmost
  release heading in `CHANGELOG.md`.

### Changed

- All bundles now target [OKF v0.2](https://github.com/GoogleCloudPlatform/knowledge-catalog/blob/main/okf/SPEC.md)
  instead of v0.1. Each bundle-root `index.md` declares `okf_version: "0.2"`;
  bundle content is otherwise unchanged. Legacy v0.1 `timestamp` fields and
  `# Citations` sections are kept, as v0.2 still accepts them.
- Bundles are validated with [`okfctl validate --no-ignore`](https://github.com/cwest/okfctl)
  instead of [`okf-lint`](https://github.com/thisismydesign/okf-lint).
  `--no-ignore` makes it check every Markdown file, including those in
  directories `okfctl` skips by default (`vendor`, `build`, `dist`, `env`, …).
  `make check-okf` now needs `okfctl` rather than `pnpm`.
- CI installs `okfctl` v0.4.0 with Go 1.26.8 via `actions/setup-go` v7.0.0
  (pinned by commit), replacing the global `pnpm` install.
- `README.md` and `AGENTS.md` describe the `okfctl`-based workflow and the
  OKF v0.2 requirements.

### Removed

- The per-bundle `.okflintrc.json` lint config. `make check-okf` now rejects
  bundles that contain one.
- Checks previously enforced through `okf-lint` rules and not covered by the
  OKF v0.2 conformance floor: required titles, descriptions and timestamps,
  timestamp format, tag types, link validity, absolute-link style, log
  presence and log date order.
