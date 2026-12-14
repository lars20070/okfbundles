# Release

Releases are driven by git tags. Pushing `vX.Y.Z` reruns CI and, if the tag, `VERSION` and `CHANGELOG.md` agree, creates a GitHub Release whose notes come from the changelog.

## Version consistency

`VERSION` holds one `X.Y.Z` line and must equal the topmost `## [X.Y.Z]` heading in `CHANGELOG.md`; [[scripts/check-version.sh]] enforces this, optionally against a release tag.

The script accepts CRLF line endings and requires at least one release heading. A `## [Unreleased]` heading is not a release heading and is ignored. It fails if any version has two headings. Given a `vX.Y.Z` argument, it also requires the tag form to be valid and its number to equal `VERSION`.

## Release notes extraction

[[scripts/release-notes.sh]] prints the body of one version's `CHANGELOG.md` section, without the heading, to serve as GitHub Release notes. GitHub shows the tag as the title.

It takes `X.Y.Z`, escapes the dots in the heading pattern, and fails unless exactly one matching heading exists and the section is non-empty. The pattern travels through `ENVIRON` rather than `awk -v`, which would reinterpret backslashes, and leading blank lines are dropped.

## Release workflow

[[.github/workflows/release.yml]] triggers on tags matching `v[0-9]+.[0-9]+.[0-9]+` and runs two jobs: the full CI workflow as a gate, then a job that checks the tag and creates the Release.

- The trigger is a digit-only Actions glob, so tags like `vX.Y.Z-rc1` never start a release; `check-version.sh` re-validates the tag with a real regex.
- Concurrency group `release-tag-<ref>` never cancels a run in flight, and its prefix differs from CI's group so the two cannot collide.
- Only the release job holds `contents: write`; the workflow default is read-only.
- The release job first runs `scripts/check-version.sh` with the tag, then looks the tag's Release up through the API.

### Idempotent release creation

Re-running the job converges: an existing Release is left untouched, so notes edited by hand on GitHub survive. Only an HTTP 404 from the lookup means the Release is absent.

Any other lookup failure, such as an authentication error or an API outage, fails the job. Notes are read from `release-notes.sh` before creation so a failing extractor cannot leave an empty Release, and creation passes `--verify-tag`.

## Release procedure

Releasing means updating `VERSION` and `CHANGELOG.md` together, merging to `main`, then tagging and pushing, as laid out in [[README.md]]. The version-consistency check runs in CI on every relevant change, not only at release time.

The check job is described in [[ci#Jobs]], and the surrounding layout in [[architecture#Validation and release flow]].
