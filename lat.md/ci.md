# CI

[[.github/workflows/ci.yml]] runs the repo's checks on GitHub. Release automation reuses it as a gate, so a release can never skip the checks; see [[release#Release workflow]].

## Workflow triggers

The workflow runs on pushes and pull requests that touch relevant paths, and is callable from other workflows. Path filters keep it quiet for unrelated edits.

The `push` and `pull_request` triggers carry identical `paths` lists, which must be kept in sync. They cover `okf/**`, `scripts/**`, `Makefile`, `VERSION`, `CHANGELOG.md`, `.github/workflows/**`, `lat.md/**` and the config files the knowledge graph links to. `workflow_call` has no filter, so releases always run every job.

## Concurrency and permissions

Runs are grouped per workflow and per branch (`head_ref` or `ref`), and a newer run cancels an in-progress one. Permissions are read-only on `contents`.

## Jobs

Four independent jobs run on `ubuntu-latest`, each checking out the repo without persisting credentials.

- `check-okf` installs Go and `okfctl`, then runs `make check-okf`; see [[checks#Bundle archive checks]].
- `check-version` runs `make check-version`; see [[release#Version consistency]].
- `shellcheck` runs `make shellcheck`; see [[checks#Shell script lint]].
- `check-lat` installs `lat` and runs `make check-lat` to validate the knowledge graph in `lat.md/`; see [[tooling#Knowledge graph]].

## Toolchain pins

Actions are pinned by commit SHA with the version in a comment, and downloaded tools by exact version, so builds are reproducible.

`actions/checkout` is v4.2.2 and `actions/setup-go` is v7.0.0 with Go 1.26.12 and caching off; `okfctl` v0.15.1 requires at least that Go version. `okfctl` is installed with `go install github.com/cwest/okfctl@v0.15.1`, and Go's bin directory is added to `PATH`. When the `okfctl` pin moves to a newer OKF spec, review the `okf_versions` list in [[scripts/check-okf.sh]].

The `check-lat` job uses `actions/setup-node` v7.2.0 with Node 24 and installs `lat.md@0.13.14` from npm. The prebuilt lat action is not used because the lat.md repository publishes no `action-v*` tag to pin. Keep the version in step with local `lat`.
