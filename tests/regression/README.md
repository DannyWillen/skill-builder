# Regressieregister (`REG-XXX`) — SkillBuilder

Beheerder: `regression-tester` · Uitvoering: `pwsh -NoProfile -File scripts/Test-SkillBuilder.ps1`

Alle vastgelegde invarianten draaien zonder blijvende neveneffecten in tijdelijke mappen (opgeruimd in `finally`).

| ID | Invariant / Bug | Scope / Tags | Testlocatie |
|---|---|---|---|
| `REG-001` | Alle `plugin/skills/*/SKILL.md` zijn `< 400` regels, geen duplicate root-skillmappen, geen altijd-aan `plugin/rules/AGENTS.md`, en geldige `plugin/plugin.json` & `config.json` (`pluginName` komt overeen). | `global`, `plugin`, `config` | `scripts/Test-SkillBuilder.ps1` (`REG-001`) |
| `REG-002` | Standalone suite scaffold via `New-SkillSuite.ps1`, gevolgd door `install-agy-plugin.ps1 -TargetDir` en `build-chat-bundles.ps1`, slaagt end-to-end. | `global`, `templates`, `standalone` | `scripts/Test-SkillBuilder.ps1` (`REG-002`) |
| `REG-003` | KB-backed suite exporteert `dist/gemini-skills/<skill>.zip` met strikt POSIX `/`-paden, root `SKILL.md` incl. YAML-frontmatter, `{{KB_PATH}}/` herschreven naar `references/`, en zowel lokale als KB-referenties gebundeld. | `global`, `gemini-skills`, `kb-backed` | `scripts/Test-SkillBuilder.ps1` (`REG-003`) |
| `REG-004` | Veilige `skills-only` installatie (`-Target gemini-cli -TargetDir`) rendert `{{KB_PATH}}` naar het lokale KB-pad en behoudt niet-gerelateerde bestaande skills in de doelmap. | `global`, `cli-install`, `gemini-cli` | `scripts/Test-SkillBuilder.ps1` (`REG-004`) |
