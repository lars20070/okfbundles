# Tooling

Besides the checks, the repo carries configuration for coding agents, editors, spell checking and automated review, plus the lat.md knowledge graph that documents the project for agents.

## Agent instructions

[[AGENTS.md]] is the project's agent guide: purpose, bundle rules, the checks and skills. `CLAUDE.md` only imports it with `@AGENTS.md`, so each agent reads the instructions once.

lat appended a generated block to `AGENTS.md`, delimited by `%% lat:begin %%` and `%% lat:end %%`. That block is owned by `lat init` and may be replaced; project guidance belongs in this graph instead.

## Skills

Both agent flavours ship two hand-written skills, `context7-docs` and `debug-third-party`, plus the generated `lat-md` authoring skill.

- `context7-docs` makes agents fetch current library docs through Context7 before writing code against a library.
- `debug-third-party` makes agents check for a known upstream bug before working around a dependency error.
- Copies live in [[.claude/skills]] for Claude Code, [[.cursor/skills]] for Cursor and, for `lat-md` only, [[.agents/skills]].

## MCP servers

The agents share the same set of project MCP servers: Context7 over stdio via `npx`, GitHub over HTTP with a bearer token from the environment, and the local lat server (`lat mcp`).

[[.mcp.json]] serves Claude Code and [[.cursor/mcp.json]] serves Cursor. The two files differ in details: Cursor omits the explicit `type` fields, pulls `@upstash/context7-mcp@latest`, and writes the token as `${env:GITHUB_TOKEN}` instead of `${GITHUB_TOKEN}`.

### Claude Code approval

[[.claude/settings.json]] sets `enableAllProjectMcpServers` to false and enables only `context7` and `github` by name. The `lat` server is registered but deliberately not enabled; enabling it is an explicit choice.

The same file sets `plansDirectory` to `.claude/plans`, so plan files stay in the repo.

## Knowledge graph

The `lat.md/` directory is this graph. `lat check` validates it, hooks run it when an agent finishes, and CI runs it too; see [[ci#Jobs]].

- Claude Code hooks in [[.claude/settings.json]] run `lat hook claude` on `UserPromptSubmit` and `Stop`.
- Cursor runs `lat hook cursor stop` from [[.cursor/hooks.json]] and gets its instructions from [[.cursor/rules]].
- `make check-lat` runs `lat check` locally; see [[Makefile]].
- `lat.md/lat.md` indexes the pages, and `lat check` fails when an entry is missing.
- `.lat-build`, `lat.md/config.local.yaml` and everything in `lat.md/.cache/` except `lat_init.json` (the init state) are git-ignored, so searches never leave files to commit.

Semantic search runs offline on a bundled model by default; hosted embeddings need `LAT_LLM_KEY` and `lat reindex --remote`.

## Spelling and review config

[[.cspell.json]] sets the dictionary language to English and whitelists project words. [[.coderabbit.yaml]] configures automated pull-request review.

The CodeRabbit setup uses the `chill` profile and a concise tone, skips bundle archives and plan files, and gives Bash, workflow and Markdown paths their own review instructions. Several lists in both files, such as Python tool names, predate this repo and have no matching code here.

## Contributor documentation

[[README.md]] tells contributors how to add a bundle and cut a release. It is the human-facing counterpart of the knowledge graph; see [[release#Release procedure]] and [[bundles#Bundle format]].
