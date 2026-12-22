# SkillBuilder — Architectuur- & Kwaliteitsinvarianten

Ononderhandelbare projectregels die naast de algemene `praxis` governance altijd gelden.

## 1. Meta-Skill & Plugin-Invarianten
- **Single Source of Truth in `plugin/skills/`:** Alle 9 meta-skills (`skill-caller` + 8 specialisten) leven uitsluitend onder `plugin/skills/`. Geen duplicate skill-mappen in de repo-root.
- **Regellimiet:** Elke `SKILL.md` onder `plugin/skills/` blijft onder **400 regels** (conservatieve marge t.o.v. de AgentSkills-limiet van 500 regels).
- **Zuiver *skill-driven*:** Voeg geen altijd-aan `plugin/rules/AGENTS.md` toe onder `plugin/`, zodat andere projecten geen onnodige context meeslepen.
- **Taalconventie:** Meta-skills onder `plugin/skills/` blijven in het Engels (imperatief, agent-readable); interactie met de operator verloopt in de taal van de operator; projectdocs en `plugin.json`-beschrijvingen blijven in het Nederlands.

## 2. Thin Skills + Optional Decoupled Knowledge Base
- **Geen hardcoded machinepaden in `plugin/`:** Externe kennisbankverwijzingen gebruiken uitsluitend `{{KB_PATH}}/relatief/pad.md` (met forward slashes `/`).
- **`renderKbPlaceholders`:** Staat standaard op `true` voor alle gegenereerde suites (strikte render- en zero-leftover verificatie). Zet dit uitsluitend op `false` in meta-skill-repo's waarvan de documentatie de letterlijke token `{{KB_PATH}}` uitlegt.

## 3. PowerShell, Encoding & Distributie-Invarianten
- **UTF-8 zonder BOM:** Alle PowerShell-scripts lezen en schrijven expliciet UTF-8 zonder BOM (`[System.Text.UTF8Encoding]::new($false)`).
- **Compatibiliteit:** Scripts blijven compatibel met zowel Windows PowerShell 5.1 als PowerShell 7 (`pwsh`). Vermijd bekende PS7-valkuilen zoals gereserveerd `$matches` en `return @($list)` op `List[T]`.
- **Gemini Skills `.zip`:** Gebruik strikt POSIX forward-slash (`/`)-paden, bewaar `SKILL.md` inclusief YAML-frontmatter in de root, en bundel lokale én gerefereerde KB-bestanden onder `references/`.
- **Veilige `skills-only` CLI-installaties:** `-Target gemini-cli` en `-Target claude-code` mogen **nooit** de bovenliggende doelmap wissen; niet-gerelateerde skills blijven altijd behouden.
