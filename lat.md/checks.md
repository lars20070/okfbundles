# Checks

Four Make targets guard the repo: `check-okf` for bundle archives, `check-version` for release metadata, `shellcheck` for scripts and `check-lat` for this graph. CI runs them all and releases reuse CI; see [[ci]].

## Bundle archive checks

`make check-okf` runs [[scripts/check-okf.sh]], which validates every `okf/*.okf.zip` against five rules and reports each failing bundle by name. It needs `okfctl` on `PATH` and exits non-zero if any rule fails.

The script verifies rule 1 first and stops there on failure. Rules 2 to 5 run per bundle inside the `check_bundle` function, which records failures in a shared status instead of aborting, so one bad bundle does not hide problems in the others. Archives are unpacked into a temporary directory removed by a trap.

### Folder contents

Rule 1: `okf/` may contain only `*.okf.zip` files. Anything else, apart from macOS metadata (`.DS_Store`, `__MACOSX`), prints the offending entries and fails the whole run immediately.

### Archive health

Rule 2: each archive must unzip cleanly. Extraction verifies every entry's CRC, so a corrupt archive fails with a message naming the bundle.

macOS cruft (`__MACOSX`, `.DS_Store`) is deleted at any depth after extraction, so it never affects later rules.

### Root directory

Rule 3: the archive must hold exactly one top-level entry, and that entry must be a directory without a `.okflintrc.json` directly beneath it.

The directory's name is not checked, and the config ban applies only at that level. See [[bundles#Bundle format]] for how this relates to the wider repository convention.

### Version declaration

Rule 4: the root `index.md` must exist and its frontmatter must contain the exact line `okf_version: "0.2"` or `okf_version: "0.3"`, with nothing after the closing quote.

`okfctl validate` treats the declaration as optional and accepts any value, and it passes a line with a trailing comment, so the script enforces the exact form itself.

The accepted versions are the `okf_versions` list at the top of the script. An unknown value fails with a message naming it; a missing, unquoted or commented line fails with a message showing the accepted lines. Add a version only after confirming the `okfctl` pin in [[ci#Toolchain pins]] validates it.

### Spec conformance

Rule 5: `okfctl validate --no-ignore` must pass on the root directory. `--no-ignore` makes it check every Markdown file, including directories it skips by default such as `vendor`, `build`, `dist` and `env`.

Those directories hold real content inside a distributed bundle. On success the script drops `okfctl`'s generic `OK:` line and prints `OK, conforms to OKF v<declared version> (<name>)`, keeping any advisory warnings.

## Version consistency check

`make check-version` runs [[scripts/check-version.sh]] to confirm `VERSION` agrees with the topmost release heading in `CHANGELOG.md`; the release workflow also calls it with the tag. Details of the invariant are in [[release#Version consistency]].

## Shell script lint

`make shellcheck` runs `shellcheck scripts/*.sh`, using the optional checks enabled in [[.shellcheckrc]].

The enabled checks are `require-variable-braces`, `check-extra-masked-returns`, `require-double-brackets` and `check-set-e-suppressed`. The scripts follow them: all use `set -euo pipefail`, braced variables, `[[ ]]` tests and path resolution independent of the working directory.

## Knowledge graph check

`make check-lat` runs `lat check` over `lat.md/`, validating wiki links, section structure and indexes. It checks this documentation graph only, never bundle content; see [[tooling#Knowledge graph]].

## Check coverage limits

The checks validate structure and OKF conformance only; they do not read bundle prose. Several OKF-level rules once enforced by the retired `okf-lint` are no longer checked.

Checks removed with `okf-lint` include required titles, descriptions and timestamps, link validity, absolute-link style, and log presence and ordering. Only what the OKF conformance floor covers remains, as recorded in [[CHANGELOG.md]]. Local runs of `make check-okf` additionally need `okfctl`, which CI installs at a pinned version.

A passing `make check-okf` therefore does not prove that links inside a bundle resolve: `okfctl validate --no-ignore` accepts a link to a missing page. Contributors must verify bundle links themselves. `make check-lat` covers only the links in `lat.md/`.
