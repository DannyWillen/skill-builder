# AGENTS.md — Skill Builder System

Projectregels en ontwerpafspraken voor het beheren en doorontwikkelen van het **Skill Builder System** in `c:\Data\R&D_AI\skill-builder`.

*(Dit bestand geldt uitsluitend voor deze ontwikkelrepository en wordt niet meegeleverd in de globale plugin.)*

## 0. Praxis Governance & Projectindex (`v1.6.0`)
- **Centrale Governance (`praxis` submodule in `.governance/`):**
  - Geactiveerde plugins via [.agents/plugins.json](.agents/plugins.json) (`praxis-core`, `praxis-qa-gates`)
  - Dispatcher-manifest via [.agents/praxis.yaml](.agents/praxis.yaml) (item-prefix `SB`, tag-prefix `sb`)
- **Projectspecifieke Regels** *(niet automatisch in `user_rules` geïnjecteerd — lees per taak/rol gericht in)*:
  - Team, domeinbouwers & contracten: [.agents/rules/project-team-and-contracts.md](.agents/rules/project-team-and-contracts.md)
  - Architectuur- & kwaliteitsinvarianten: [.agents/rules/project-architecture-invariants.md](.agents/rules/project-architecture-invariants.md)
- **Specificaties, Backlog & Regressie:** [specs/work-items/BACKLOG.md](specs/work-items/BACKLOG.md), [specs/work-items/ARCHIVE.md](specs/work-items/ARCHIVE.md), [tests/regression/README.md](tests/regression/README.md)
- **Verificatie-Runbook (strikt sequentieel):**
  - Impact-selectie: `uv run --project .governance/tooling praxis-dispatch --repo-root . select-verification`
  - Status / lock: `uv run --project .governance/tooling praxis-dispatch --repo-root . status`
  - Regressie & smoke-tests (`REG-001`..`REG-004`): `pwsh -NoProfile -File scripts/Test-SkillBuilder.ps1`

## 1. Architectuurprincipes (altijd respecteren)
- **Single Source of Truth in `plugin/skills/`:** Alle 9 meta-skills (`skill-caller` + 8 specialisten) leven uitsluitend onder `plugin/skills/`. Geen duplicate skill-mappen in de repo-root.
- **Gegeneraliseerd raamwerk:** De scripts in `scripts/` en sjablonen in `templates/` bouwen voort op het *Thin Skills, Optional Decoupled Knowledge Base*-model uit `vdab-dna-stakeholder-engagement-skills`, maar werken declaratief vanuit `config.json` voor zowel **KB-backed** (`{{KB_PATH}}`) als **standalone** (`knowledgeBasePath: null`) suites.
- **Plugin puur *skill-driven*:** Voeg geen altijd-aan `plugin/rules/AGENTS.md` toe, zodat andere projecten geen onnodige context meeslepen.
- **Taalconventie:** Meta-skills onder `plugin/skills/` blijven in het Engels (imperatief, agent-readable, `< 400` regels per `SKILL.md`), met de taalregel in `skill-caller` dat interactie met de operator in de taal van de operator verloopt (bv. Nederlands of Engels). Projectdocumentatie (`README.md`, `AGENTS.md`, `ROADMAP.md`, `plugin/README.md`) en `plugin.json`-beschrijvingen zijn in het Nederlands.

## 2. Configuratie & Encoding
- Centrale configuratie staat in [config.json](config.json).
- Alle PowerShell-scripts gebruiken expliciet **UTF-8 (zonder BOM)** bij lezen en schrijven en blijven compatibel met zowel Windows PowerShell 5.1 als PowerShell 7 (`pwsh`).
- Onder `plugin/` mogen nooit hardcoded machinepaden staan.

## 3. Werkwijze na wijzigingen
- **Na wijziging aan `plugin/plugin.json` of een meta-skill in `plugin/skills/`:**
  1. `.\scripts\install-agy-plugin.ps1` (werkt `%USERPROFILE%\.gemini\config\plugins\skill-builder` bij; gebruik `-Target gemini-cli` of `-Target claude-code` voor veilige *skills-only* installatie).
  2. `.\scripts\build-chat-bundles.ps1` (werkt `dist/gemini-skills/*.zip`, `dist/knowledge-pack/`, `dist/gemini-gem/` en `dist/claude-project/` bij).
- **Na wijziging aan `templates/` of `scripts/`:**
  - Smoke-test `.\scripts\New-SkillSuite.ps1` in een tijdelijke map en ruim die daarna op.
- `dist/` is gegenereerde output en blijft in `.gitignore`.
