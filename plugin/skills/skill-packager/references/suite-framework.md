# Generalized Skill Suite Framework Reference

Load this file in Step 0 of `skill-packager` before scaffolding, configuring, or exporting a skill suite.

This framework generalizes the "Thin Skills, Decoupled Knowledge Base" architecture established in `vdab-dna-stakeholder-engagement-skills` so it supports **both** KB-backed domain suites and standalone skill suites.

## 1. Repository Layout

Every packaged skill suite follows this standard layout:

```text
<suite-repo>/
├── config.json                     # Central declarative suite & export config (committed)
├── config.local.json               # Optional local override (gitignored)
├── .gitignore                      # Ignores dist/ and config.local.json
├── AGENTS.md                       # Dev-only rules for maintaining this repo (NOT shipped)
├── README.md                       # Setup, architecture & platform distribution guide
├── ROADMAP.md                      # Phase 1 realized + Phase 2/3 backlog
├── plugin/                         # Single source of truth shipped to Antigravity
│   ├── plugin.json                 # Antigravity plugin manifest
│   ├── README.md                   # Concise overview of bundled skills
│   └── skills/
│       └── <skill-name>/
│           ├── SKILL.md            # Core instructions (uses {{KB_PATH}} if KB-backed)
│           ├── references/         # Optional on-demand docs
│           ├── scripts/            # Optional executable logic
│           └── assets/             # Optional static templates/data
├── scripts/
│   ├── Resolve-Config.ps1          # Shared UTF-8, path resolution & placeholder renderer
│   ├── install-agy-plugin.ps1      # Multi-target installer: antigravity, gemini-cli, claude-code
│   └── build-chat-bundles.ps1      # Generates dist/ (.zip Gemini Skills, Gems & Claude Projects)
└── dist/                           # Generated output (gitignored, rebuildable)
    ├── BUILD-INFO.md
    ├── gemini-skills/              # Upload-ready POSIX .zip packages (SKILL.md + references/)
    │   ├── <skill-name>/
    │   └── <skill-name>.zip
    ├── knowledge-pack/             # Combined Markdown files for chat upload
    ├── gemini-gem/
    │   ├── gem-instructies-alles-in-een.md
    │   └── per-skill/<skill-name>.md
    └── claude-project/
        └── claude-project-instructions.md
```

## 2. Architecture Principles

1. **Thin Skills, Optional Decoupled Knowledge Base:** Never copy large domain reference documents into `SKILL.md`.
   - **KB-Backed Mode:** Store domain truth in an external, tool-agnostic repository (SSoT). Skills reference files via `{{KB_PATH}}/relative/path.md` (forward slashes) organized into progressive disclosure layers.
   - **Standalone Mode:** Store skill-specific reference files in `plugin/skills/<skill-name>/references/`. Set `knowledgeBasePath` to `null` in `config.json`.
2. **Purely Skill-Driven Plugins:** Do **not** ship an always-on `plugin/rules/AGENTS.md`. That prevents unrelated projects from loading domain context unnecessarily.
3. **Zero Hardcoded Machine Paths in `plugin/`:** Always use `{{KB_PATH}}` inside `plugin/` source files. Scripts render it at install time or rewrite it to Knowledge Pack filenames at chat-export time.
4. **Explicit UTF-8 (No BOM):** All PowerShell scripts read and write UTF-8 without BOM (`[System.Text.UTF8Encoding]::new($false)`) so diacritics and symbols (`ë`, `é`, `→`, `—`) remain intact across Windows PowerShell 5.1 and PowerShell 7.

## 3. Declarative `config.json` Schema

```json
{
  "pluginName": "my-skill-suite",
  "displayName": "My Skill Suite",
  "envVarName": "MY_SKILL_SUITE_KB_PATH",
  "knowledgeBasePath": "../my-knowledge-base",
  "chatBundles": {
    "assistantTitle": "My Domain Coach",
    "assistantIntro": "You are a practical domain coach...",
    "modeGuidance": "Optional extra instructions for switching between skills.",
    "knowledgePacks": [
      {
        "outputFile": "01-quick-reference.md",
        "title": "Knowledge Pack 01 — Quick Reference",
        "subtitle": "Daily templates and decision trees.",
        "sourceBase": "kb",
        "sources": [
          "README.md",
          "veldgids/*.md",
          "sjablonen/*.md"
        ]
      }
    ],
    "pathRewriteRules": [
      {
        "pattern": "\\{\\{KB_PATH\\}\\}[/\\\\]veldgids[/\\\\][^\\s\\)`]+",
        "replacement": "01-quick-reference.md"
      }
    ]
  }
}
```

Field reference:
- `pluginName` *(required)*: kebab-case identifier matching `plugin/plugin.json` `name` and Antigravity install folder.
- `displayName` *(optional)*: human-readable suite title for chat headers and reports.
- `envVarName` *(optional)*: environment variable name checked for KB path overrides (defaults to `SKILL_SUITE_KB_PATH` if omitted).
- `knowledgeBasePath` *(required, nullable)*: relative path (resolved from repo root), absolute path, `~/...` path, or `null` for Standalone Mode.
- `renderKbPlaceholders` *(optional, boolean, default `true`)*: set to `false` only for meta-skill suites whose documentation mentions the literal token `{{KB_PATH}}` without resolving a Knowledge Base.
- `chatBundles.knowledgePacks[]`: each entry builds one file in `dist/knowledge-pack/<outputFile>`.
  - `sourceBase`: `"kb"` (relative to resolved `knowledgeBasePath`, default) or `"repo"` (relative to suite repository root).
  - `sources`: array of relative file paths or simple glob patterns (e.g., `docs/*.md`).
- `chatBundles.pathRewriteRules[]`: optional regex `{ "pattern", "replacement" }` pairs applied when generating chat instructions, replacing local `{{KB_PATH}}/...` references with the corresponding uploaded Knowledge Pack filename.

## 4. Path Resolution Precedence

`scripts/Resolve-Config.ps1` resolves `knowledgeBasePath` in strict priority order:

1. **CLI parameter:** `-KnowledgeBasePath <path>` *(relative to current shell directory)*
2. **Environment variable:** `$env:<envVarName>` *(relative to repo root)*
3. **Local override file:** `config.local.json` *(gitignored; relative to repo root)*
4. **Default config:** `config.json` *(relative to repo root)*

Paths starting with `~/` or `~\` expand to the user profile directory.

## 5. Multi-Platform Distribution

`install-agy-plugin.ps1` supports `-Target antigravity | gemini-cli | claude-code`, `-TargetDir <path>`, `-KnowledgeBasePath <path>`, and `-SkillsOnly`. Non-Antigravity targets automatically run in `skills-only` mode so unrelated skills in `~/.gemini/skills/` or `~/.claude/skills/` are never deleted.

| Platform | Mechanism | After KB update | After `SKILL.md` update |
| :--- | :--- | :--- | :--- |
| **Antigravity** | `.\scripts\install-agy-plugin.ps1` → `%USERPROFILE%\.gemini\config\plugins\<pluginName>` | Live immediately (no reinstall) | Re-run `install-agy-plugin.ps1` |
| **Gemini Skills (`.zip`)** | `.\scripts\build-chat-bundles.ps1` → import `dist/gemini-skills/<skill-name>.zip` via *Customize → Skills → Import / Upload* (POSIX paths, root `SKILL.md` with frontmatter + bundled local & KB `references/`) | Re-run & re-import `.zip` | Re-run & re-import `.zip` |
| **Gemini CLI** | `.\scripts\install-agy-plugin.ps1 -Target gemini-cli` → `%USERPROFILE%\.gemini\skills\<skill-name>` (preserves other skills) | Live immediately (no reinstall) | Re-run with `-Target gemini-cli` |
| **Claude Code** | `.\scripts\install-agy-plugin.ps1 -Target claude-code` → `%USERPROFILE%\.claude\skills\<skill-name>` (preserves other skills; optional `-TargetDir`) | Live immediately (no reinstall) | Re-run with `-Target claude-code` |
| **Gemini Gems *(legacy/compat)*** | `.\scripts\build-chat-bundles.ps1` → upload `dist/knowledge-pack/*.md` + paste `dist/gemini-gem/gem-instructies-alles-in-een.md` (or `per-skill/*.md`) | Re-run & replace uploaded packs | Re-run & update Gem instructions |
| **Claude Projects** | `.\scripts\build-chat-bundles.ps1` → upload `dist/knowledge-pack/*.md` + paste `dist/claude-project/claude-project-instructions.md` | Re-run & replace uploaded packs | Re-run & update Project instructions |
