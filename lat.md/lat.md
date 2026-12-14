This directory defines the high-level concepts, business logic, and architecture of this project using markdown. It is managed by [lat.md](https://www.npmjs.com/package/lat.md) — a tool that anchors source code to these definitions. Install the `lat` command with `npm i -g lat.md` and run `lat --help`.

- [[architecture]] — Repository purpose, layout and the validation-to-release flow
- [[bundles]] — Bundle archive format: enforced rules and conventions
- [[checks]] — The check-okf, check-version, shellcheck and check-lat targets and what they enforce
- [[release]] — Version consistency, release notes and the tag-driven release workflow
- [[ci]] — GitHub Actions CI jobs, triggers and toolchain pins
- [[tooling]] — Agent, MCP, skill and review configuration, and the lat graph itself
