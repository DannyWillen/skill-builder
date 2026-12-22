# Roadmap — Skill Builder System

> **Doel:** Overzicht van wat in Fase 1 (MVP) is gerealiseerd en welke uitbreidingen bewust voor Fase 2 en 3 zijn geparkeerd.  
> **Laatst bijgewerkt:** `2026-12-22`

---

## Fase 1 — MVP *(gerealiseerd)*

- Herstructurering van de 8 bestaande `skill-building-system` meta-skills onder `plugin/skills/`.
- Uitbreiding naar **9 samenwerkende meta-skills**:
  - Nieuwe meta-skill **`skill-packager`** (+ `references/suite-framework.md`).
  - **`skill-ideator` v1.3** met **Suite Mode** (`SKILL SUITE PROPOSAL`: MVP + Phase 2 Roadmap).
  - **`skill-architect` v1.3** met het optionele *Thin Skill + Decoupled Knowledge Base* (`{{KB_PATH}}`) patroon.
  - **`skill-caller` v1.3** met **Suite Pipeline**, **Packaging Pipeline** en operator-taalregel.
- Gegeneraliseerde scripts & sjablonen op basis van `vdab-dna-stakeholder-engagement-skills`:
  - `scripts/Resolve-Config.ps1` (ondersteunt zowel `KB-Backed` als `Standalone` modus, dynamische `envVarName`, UTF-8 zonder BOM).
  - `scripts/install-agy-plugin.ps1` (multi-target: `antigravity`, `gemini-cli`, `claude-code` + `-SkillsOnly`, valideert `plugin.json`, rendert `{{KB_PATH}}`, faalt veilig bij ontbrekend KB-pad).
  - `scripts/build-chat-bundles.ps1` (declaratief vanuit `config.json`: uploadklare **Gemini Skills `.zip`** in `dist/gemini-skills/` met POSIX-paden en gebundelde lokale + KB-`references/`, plus `knowledge-pack/`, `gemini-gem/` en `claude-project/`).
  - `scripts/New-SkillSuite.ps1` + `templates/` (scaffolder voor nieuwe skill-suite repo's).
- `skill-builder` zelf verpakt als zuiver *skill-driven* Antigravity-plugin met gegenereerde chat-bundels.

---

## Fase 2 — Verdieping & Automatisering *(gepland)*

| Item | Type | Doel & Inhoud | Trigger om op te pakken |
| :--- | :--- | :--- | :--- |
| **Automatische skill-validatie CLI** | Tooling | PowerShell-validator (`Test-SkillPackage.ps1`) die frontmatter-regels (naam, lengte description, `< 500` regels, geen hardcoded paden, geen kapotte `references/`-links) automatisch controleert. | Zodra suites vaker door meerdere auteurs worden uitgebreid. |
| **Geïsoleerde Subagent-rollen (`agents/`)** | Subagents | Optionele aparte rollen voor een strikt onbevooroordeelde **`skill-challenger`** of **`skill-grader`** in een eigen contextvenster. | Als zelf-evaluatie in dezelfde conversatie te mild blijkt. |
| **Dry-run / interactieve suite-migratie** | Script | Hulpscript om een bestaande losse skill-folder of oudere repo (zoals met hardcoded scripts) te migreren naar het declaratieve `config.json`-model. | Bij het overzetten van bestaande domeinsuites. |
| **Sync-/drift-check** | Tooling | Check-script dat waarschuwt wanneer bronbestanden of de externe KB nieuwer zijn dan `dist/BUILD-INFO.md`. | Bij frequent onderhoud van KB-backed chat-bundels. |

---

## Fase 3 — Team- & Organisatieschaal *(optioneel, op vraag)*

| Item | Doel & Inhoud | Trigger |
| :--- | :--- | :--- |
| **Gedeelde Git-template & CI-validatie** | `skill-builder` en aangemaakte suites publiceren met automatische checks in Git (JSON, frontmatter, placeholder-parity, line counts). | Zodra meerdere collega's samen skills ontwikkelen en beheren. |
| **Lichte MCP-server voor skill-catalogus** | Centrale index van alle suites/skills en live doorzoekbare KB-bronnen via MCP voor Antigravity en Claude Desktop. | Wanneer het aantal suites en kennisbanken te groot wordt voor lokale chat-uploads. |
