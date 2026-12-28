# SkillBuilder — Projectindex & Verificatie-Runbook

Ontwikkelrepository voor het **Skill Builder System** *(geldt uitsluitend voor deze repo; wordt niet meegeleverd in de globale plugin)*.

- **Centrale Governance (`praxis`, via `~/.praxis` Hub — ADR-0006):**
  - Geactiveerde plugins: [.agents/plugins.json](.agents/plugins.json) (`praxis-core`, `praxis-qa-gates` — generieke Praxis-regels leven centraal, niet hier dupliceren)
  - Dispatcher-manifest: [.agents/praxis.yaml](.agents/praxis.yaml) (item-prefix `SB`, tag-prefix `sb`, globale CLI: `praxis-dispatch`)
- **Projectspecifieke Regels** *(niet automatisch in `user_rules` geïnjecteerd — lees per taak/rol gericht in)*:
  - Team, domeinbouwers & contracten: [.agents/rules/project-team-and-contracts.md](.agents/rules/project-team-and-contracts.md)
  - Architectuur- & kwaliteitsinvarianten: [.agents/rules/project-architecture-invariants.md](.agents/rules/project-architecture-invariants.md)

---

## 1. Projectstructuur-Index

- **Meta-skills & plugin (SSOT):** `plugin/skills/` (`skill-caller` + 8 specialisten), `plugin/plugin.json`, `plugin/README.md`
- **Tooling, sjablonen & manifest:** `config.json`, `scripts/`, `templates/` (`dist/` is gegenereerde output in `.gitignore`)
- **Specificaties, backlog & regressie:** [specs/work-items/BACKLOG.md](specs/work-items/BACKLOG.md), [specs/work-items/ARCHIVE.md](specs/work-items/ARCHIVE.md), [tests/regression/README.md](tests/regression/README.md)

---

## 2. Projectspecifieke Verificatiepoorten & Werkwijze

Gebruik `praxis-dispatch select-verification --item <ID>` (en `praxis-dispatch status` / `praxis-dispatch doctor --repo-root . --strict`) voor impact-gebaseerde selectie; voer poorten strikt sequentieel uit:

1. **Plugin-installatie** *(na wijziging in `plugin/` of `scripts/`)*: `pwsh -NoProfile -File scripts/install-agy-plugin.ps1` *(of `-Target gemini-cli` / `-Target claude-code`)*
2. **Chat-bundels & Gemini Skills `.zip`**: `pwsh -NoProfile -File scripts/build-chat-bundles.ps1`
3. **Regressie & smoke-tests (`REG-001`..`REG-004`)**: `pwsh -NoProfile -File scripts/Test-SkillBuilder.ps1`
4. **Suite-scaffold smoke-test** *(na wijziging in `templates/` of `scripts/`)*: test `scripts/New-SkillSuite.ps1` in een tijdelijke map en ruim die op.
