# okfbundles

A collection of [Open Knowledge Format](https://github.com/open-knowledge-format/open-knowledge-format)
(OKF) bundles: small wikis written as markdown with YAML frontmatter. Each bundle sits in [okf/](okf/) as a `<name>.okf.zip` file. New bundles target [OKF v0.3](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md).

## Add a bundle

1. Build the bundle as a single folder. Its root holds `index.md`, whose
   frontmatter declares `okf_version: "0.3"` as an exact line, with nothing after the closing quote.
   Every other `.md` file except `index.md` and `log.md` needs frontmatter with
   a non-empty `type`; those two are reserved and take no frontmatter.

   OKF v0.3 resolves a link or path without a leading `/` from the directory
   of the file that holds it; a leading `/` selects the bundle root. Use
   `/`-rooted links. `okfctl bundle init` creates a starter bundle with a v0.3
   `index.md` and a `log.md`.

2. Zip the folder itself, so the archive holds one root directory:

   ```sh
   zip -r okf/MyBundle.okf.zip MyBundle
   ```

3. Commit on a branch and open a pull request. CI lints every bundle with
   [`okfctl`](https://github.com/cwest/okfctl) (`okfctl validate`), which
   checks it against the OKF spec.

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
