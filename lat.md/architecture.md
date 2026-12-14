# Architecture

okfbundles is a content repository, not an application: it stores Open Knowledge Format wikis as zip archives and guards them with shell checks, a Makefile and GitHub Actions workflows.

## Purpose

The repo collects vendor-neutral OKF v0.2 and v0.3 wikis (markdown with YAML frontmatter) that humans and agents can read, and keeps each archive conformant as it changes.

The format is defined by the [Open Knowledge Format spec](https://github.com/open-knowledge-format/open-knowledge-format/blob/main/SPEC.md). The repo ships no runtime code. Contributions are new or updated bundles; the tooling around them only validates and releases. See [[bundles]] for the bundle format and [[checks]] for the validation rules.

## Repository layout

Content lives in `okf/`, validation scripts in `scripts/`, automation in `.github/workflows/`, and release metadata in `VERSION` and `CHANGELOG.md`; agent and editor configuration sits in dot-directories.

- [[okf]] holds only `*.okf.zip` bundle archives, one per bundle.
- [[scripts]] holds the three Bash scripts behind the Makefile targets and the release workflow.
- [[Makefile]] exposes `check-okf`, `check-version`, `shellcheck` and `check-lat`, which CI and contributors both call.
- [[.github/workflows]] holds `ci.yml` and `release.yml`; see [[ci]] and [[release]].
- [[VERSION]] and [[CHANGELOG.md]] carry the release version; see [[release#Version consistency]].
- [[AGENTS.md]] and [[README.md]] carry contributor and agent instructions; see [[tooling]].

## Validation and release flow

A change to a bundle is checked locally with make targets, checked again by the CI workflow on push and pull request, and shipped by pushing a version tag that reruns CI before creating a GitHub Release.

1. A contributor builds or edits a bundle folder and zips it into `okf/`, as described in [[README.md]].
2. `make check-okf` unpacks every archive and validates it; see [[checks#Bundle archive checks]].
3. [[ci#Workflow triggers]] reruns the same targets on GitHub for pushes and pull requests that touch relevant paths.
4. Bumping `VERSION` and `CHANGELOG.md` together and pushing a `vX.Y.Z` tag starts [[release#Release workflow]], which reuses the whole CI workflow as its gate.
