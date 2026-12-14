# okfbundles

A collection of [Open Knowledge Format](https://github.com/open-knowledge-format/open-knowledge-format)
(OKF) bundles: small wikis written as markdown with YAML frontmatter.

Each bundle sits in [okf/](okf/) as a `<name>.okf.zip` file. New bundles target
[OKF v0.3](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md). Existing OKF v0.2 bundles stay as they are and are not
upgraded; the checks accept both versions.

## Add a bundle

1. Build the bundle as a single folder. Its root holds `index.md`, whose
   frontmatter declares `okf_version: "0.3"` (the checks also accept `"0.2"`
   for existing bundles) as an exact line, with nothing after the closing quote.
   Every other `.md` file except `index.md` and `log.md` needs frontmatter with
   a non-empty `type`; those two are reserved and take no frontmatter. Don't
   add a `.okflintrc.json`; the checks reject it.

   OKF v0.3 resolves a link or path without a leading `/` from the directory
   of the file that holds it; a leading `/` selects the bundle root. Use
   `/`-rooted links. `okfctl bundle init` creates a starter bundle with a v0.3
   `index.md` and a `log.md`.

2. Zip the folder itself, so the archive holds one root directory:

   ```sh
   zip -r okf/MyBundle.okf.zip MyBundle
   ```

3. Run the checks (they need [`okfctl`](https://github.com/cwest/okfctl),
   e.g. `go install github.com/cwest/okfctl@v0.15.1`, which needs Go 1.26.12
   or newer):

   ```sh
   make check-okf
   ```

4. Commit on a branch and open a pull request. CI runs the same checks again.

## Update the knowledge graph

The `lat.md/` directory documents the repo's architecture and checks for
agents and humans. After changing scripts, workflows or bundle rules, update
the matching pages and run the check (it needs [`lat`](https://www.npmjs.com/package/lat.md),
e.g. `npm install --global lat.md@0.13.14`):

```sh
make check-lat
```

## Cut a release

1. Set the new version in `VERSION` and add a matching
   `## [X.Y.Z] - YYYY-MM-DD` section at the top of `CHANGELOG.md`.
   `make check-version` confirms the two agree.

2. Merge to `main`, then tag and push:

   ```sh
   git tag v0.1.0
   git push origin v0.1.0
   ```

   The release workflow reruns CI, checks the tag against `VERSION` and
   `CHANGELOG.md`, and creates a GitHub Release whose notes are that
   version's changelog section.
