---
name: skill-packager
description: Packages one or more validated skills into a reusable multi-platform skill suite repository using the generalized Thin Skills + optional Decoupled Knowledge Base framework. Scaffolds config.json, Antigravity plugin manifests, and multi-target export scripts for Antigravity, Gemini Skills (.zip), Gemini CLI, Gemini Gems, Claude Projects, and Claude Code, installs the plugin/skills, and builds chat bundles. Use after skills pass skill-grader with PUBLISH, or when the user wants to package, deploy, export, or distribute a skill suite across Antigravity, Gemini Skills, Gemini CLI, Gemini Gems, Claude Projects, or Claude Code.
metadata:
  family: skill-building-system
  version: "1.1"
---

## Purpose
Package validated skills into a standardized, portable skill suite repository that deploys cleanly as an Antigravity plugin, installs safely into Gemini CLI and Claude Code (`skills-only` mode), and exports upload-ready Gemini Skills (`.zip`) plus Gemini Gem and Claude Project bundles — without locking domain knowledge inside `SKILL.md` files.

## Without This Skill
Without skill-packager, finished skills remain loose folders with hardcoded machine paths, no plugin manifest, and no repeatable export path to chat platforms. Domain knowledge drifts when copied into multiple prompts, and installing or updating a suite across tools becomes manual and error-prone.

## When to Activate
- A skill or skill suite has received `PUBLISH` from `skill-grader` and needs packaging or distribution
- The user wants to create a new skill-suite repository from a template
- The user wants to export skills for Gemini Gems, Claude Projects, or Claude Code
- `skill-caller` routes here at the end of the Suite Pipeline or in the Packaging Pipeline

Do not activate to design individual `SKILL.md` structure (use `skill-architect`) or to grade skill quality (use `skill-grader`).

## Setup
Load `references/suite-framework.md` before executing any step. All `config.json` fields, path precedence rules, `{{KB_PATH}}` conventions, and multi-platform export details are defined there. Do not proceed without it.

## Process

### Step 1 — Determine Suite Mode
Decide between the two supported modes:
- **KB-Backed Mode**: One or more skills read from an external, tool-agnostic Knowledge Base (Single Source of Truth) via `{{KB_PATH}}/relative/path.md`.
- **Standalone Mode**: All reference material lives inside each skill's `references/` directory (or repo-local files); `knowledgeBasePath` is `null`.

IF a skill body contains `{{KB_PATH}}` → mode MUST be **KB-Backed**.

### Step 2 — Collect Suite Metadata
Confirm the following values (reuse anything already provided by `skill-caller` or `skill-ideator` — do not re-ask):
- `OutputDir`: target repository path for the skill suite
- `PluginName`: lowercase kebab-case identifier (`^[a-z0-9]+(-[a-z0-9]+)*$`), unique across installed Antigravity plugins
- `DisplayName`: human-readable suite title
- `Description`: concise summary for `plugin.json`
- `KnowledgeBasePath`: external KB path (relative to repo root preferred, or absolute/`~/`) — empty for Standalone Mode
- `EnvVarName`: environment variable override name (default `<PLUGIN_NAME>_KB_PATH`, uppercase with `-` → `_`)
- `chatBundles`: Knowledge Pack groupings (`outputFile`, `sourceBase`, `sources`) and `pathRewriteRules` (if KB-Backed)

IF any required field is missing, ask the user only for the missing fields in one compact exchange.

### Step 3 — Scaffold or Update the Suite Repository
- **New repository**: Run the scaffolder script from the `skill-builder` repository:
  ```powershell
  .\scripts\New-SkillSuite.ps1 `
    -OutputDir "<OutputDir>" `
    -PluginName "<PluginName>" `
    -DisplayName "<DisplayName>" `
    -Description "<Description>" `
    -KnowledgeBasePath "<KnowledgeBasePath-or-empty>" `
    -EnvVarName "<EnvVarName>"
  ```
- **Existing repository**: Preserve existing customizations; update `config.json`, `plugin/plugin.json`, and `plugin/README.md` only where needed.

### Step 4 — Place & Verify Validated Skills
Copy each `PUBLISH`-graded skill package into `<OutputDir>/plugin/skills/<skill-name>/`.

Run these mandatory checks across `<OutputDir>/plugin/`:
1. **No hardcoded machine paths**: grep for drive letters (`C:\`, `D:\`), user home paths (`/Users/`, `C:\Users\`), or hardcoded local KB paths. Replace any KB reference with `{{KB_PATH}}/relative/path.md` (forward slashes).
2. **No always-on `plugin/rules/AGENTS.md`**: confirm `plugin/rules/` does not exist unless the user explicitly requested a global rule (warn before allowing it).
3. **Valid `plugin/plugin.json`**: confirm `name` matches `config.json` `pluginName`, valid JSON, and `suggestedPrompts` reflect the actual skills.
4. **Placeholder parity**: if any skill uses `{{KB_PATH}}`, confirm `config.json` `knowledgeBasePath` is configured (or overridden via env var / `-KnowledgeBasePath`).

If any check fails, fix it before proceeding to Step 5.

### Step 5 — Install Plugin / Skills & Build Export Bundles
From `<OutputDir>`, run the relevant scripts:
1. `.\scripts\install-agy-plugin.ps1` (default `-Target antigravity`; use `-Target gemini-cli` or `-Target claude-code` for safe `skills-only` installation that preserves unrelated skills, or pass `-KnowledgeBasePath` / `-TargetDir` / `-SkillsOnly`)
2. `.\scripts\build-chat-bundles.ps1` (builds `dist/gemini-skills/<skill-name>.zip` with POSIX paths + `references/`, plus `dist/knowledge-pack/`, `dist/gemini-gem/`, and `dist/claude-project/`)

Verify:
- Exit code 0 for both scripts
- Zero unrendered `{{KB_PATH}}` placeholders in installed `.md` files and in `dist/` (unless `renderKbPlaceholders: false` for meta-skill literal docs mode)
- All expected skills listed in installer output, `dist/gemini-skills/*.zip`, and `dist/gemini-gem/per-skill/`
- `dist/BUILD-INFO.md` generated cleanly

### Step 6 — Output the Skill Package Report
```
SKILL PACKAGE REPORT
--------------------
Suite:             [PluginName] ([DisplayName])
Mode:              KB-BACKED / STANDALONE
Repository:        [OutputDir]
Knowledge Base:    [resolved path or "none (standalone)"]
Skills packaged:   [n] ([comma-separated names])
Antigravity:       [installed path] — customization://[PluginName]
CLI Targets:       gemini-cli (~/.gemini/skills) / claude-code (~/.claude/skills) [installed or "not run"]
Gemini Skills:     dist/gemini-skills/ ([n] .zip packages)
Chat bundles:      dist/knowledge-pack/ ([n] files)
                   dist/gemini-gem/gem-instructies-alles-in-een.md
                   dist/gemini-gem/per-skill/ ([n] files)
                   dist/claude-project/claude-project-instructions.md
                   dist/BUILD-INFO.md
Checks passed:     [no hardcoded paths / no always-on AGENTS.md / valid plugin.json / zero leftover placeholders]
Next actions:      [1-3 concrete steps, e.g. import .zip in Gemini Customize → Skills, upload packs to Gemini Gem / Claude Project]
```

## Special Cases

### Plugin name collision detected
Before running `install-agy-plugin.ps1`, inspect `%USERPROFILE%\.gemini\config\plugins` (or `~/.gemini/config/plugins`). If another plugin already uses `PluginName` and is NOT the same suite being updated, halt and ask the user to choose a new `PluginName`.

### KB-Backed skill but Knowledge Base path does not exist yet
Warn the user explicitly. Do NOT strip `{{KB_PATH}}` placeholders. Either ask for the correct path or scaffold with a documented relative placeholder path and defer installation until the KB exists.

### Packaging a single skill into an existing suite
Skip Step 3 scaffolding. Add the skill under `<OutputDir>/plugin/skills/<skill-name>/`, update `plugin/README.md` (and `config.json` `chatBundles` if new KB files are needed), run `skill-librarian` redundancy check if not yet run, then run Steps 4–6.

### Target is Gemini CLI or Claude Code only
Run `.\scripts\install-agy-plugin.ps1 -Target gemini-cli` (installs to `~/.gemini/skills/<skill-name>/`) or `.\scripts\install-agy-plugin.ps1 -Target claude-code` (installs to `~/.claude/skills/<skill-name>/`). Both run in safe `skills-only` mode that updates only the suite's own skill folders without touching unrelated skills. Add `-TargetDir "<custom-dir>"` to install to a project-local or test folder.

### Target is Gemini Skills (`.zip` upload)
Run `.\scripts\build-chat-bundles.ps1` and deliver `dist/gemini-skills/<skill-name>.zip`. Each archive uses POSIX forward-slash paths, keeps `SKILL.md` (including YAML frontmatter) at the root, and bundles local folders plus referenced `{{KB_PATH}}/...` files under `references/` with relative links. Instruct the user to import via Gemini → **Customize → Skills → Import / Upload**.

### User requests an always-on global rule (`plugin/rules/AGENTS.md`)
Explain that always-on rules leak context into unrelated projects. Prefer skill-driven progressive disclosure. Only include `plugin/rules/AGENTS.md` if the user explicitly confirms they want global activation.

## What NOT to Do
- Do not copy external Knowledge Base content into `SKILL.md` files.
- Do not leave hardcoded machine paths inside `plugin/`.
- Do not install a plugin without checking for `{{KB_PATH}}` placeholder resolution.
- Do not commit `dist/` or `config.local.json` — keep both in `.gitignore`.
- Do not package ungraded or FAIL/REVISE skills without explicit user override (flag the override in the report header).

## Connections to Other Skills
Handoff format back to `skill-caller`:
Pass the complete `SKILL PACKAGE REPORT` block produced in Step 6.

- Receives `PUBLISH`-graded skills from **skill-caller** (after **skill-librarian** suite check when packaging 2+ skills)
- Relies on **skill-architect** having used `{{KB_PATH}}/...` for KB-Backed skills
- References **skill-librarian** for suite-level catalog and redundancy verification before packaging
- Returns `SKILL PACKAGE REPORT` to **skill-caller** to close the Suite or Packaging Pipeline
