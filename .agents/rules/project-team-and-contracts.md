# SkillBuilder — Projectspecifiek Teamprofiel, Contracten & Versiebeheer

Dit profiel vult de geactiveerde `praxis` governance-plugins (`praxis-core`, `praxis-qa-gates`) aan met de concrete domeinbouwers, contracten en repository-instellingen van **SkillBuilder**.

---

## 1. Domeinbouwers & Exclusieve Mapgrenzen

| Rol in Swarm | Categorie | Exclusieve Mapscope | Kernverantwoordelijkheid |
|---|---|---|---|
| `meta-skills-author` | Meta-skills | `plugin/skills/`, `plugin/plugin.json`, `plugin/README.md` | Ontwikkelt en onderhoudt de 9 meta-skills (`skill-caller` + 8 specialisten) en het plugin-manifest. |
| `tooling-builder` | Tooling & Sjablonen | `scripts/`, `templates/`, `config.json` | Beheert de PowerShell-scripts (`Resolve-Config.ps1`, `install-agy-plugin.ps1`, `build-chat-bundles.ps1`, `New-SkillSuite.ps1`) en suite-sjablonen. |
| `technical-writer` | Documentatie | `README.md`, `ROADMAP.md`, `specs/` | Houdt gebruikersgidsen, roadmap en specificaties synchroon. |
| `regression-tester` | QA / Regressie | `tests/regression/` | Borgt opgeloste bugs en architectuurinvarianten (`REG-XXX`) in het regressieregister. |
| `verifier` | Release-poort | `tests/`, `scripts/Test-SkillBuilder.ps1` | Draait alle verificatiepoorten uit `AGENTS.md` (strikt sequentieel) bij oplevering. |

---

## 2. Configuratie- & Handoff-Contracten

- **Centraal manifest (`config.json`):** Declaratieve bron voor `pluginName`, `displayName`, `envVarName`, `knowledgeBasePath` (nullable voor standalone), `renderKbPlaceholders` (optioneel `false` voor meta-skill-documentatie) en `chatBundles` (`knowledgePacks[]`, `pathRewriteRules[]`).
- **Handoff-blokken tussen meta-skills:** Houd de vaste headers eenduidig over wijzigingen heen:
  `SKILL BRIEF`, `SKILL SUITE PROPOSAL`, `SKILL BLUEPRINT`, `SKILL TEST REPORT`, `SKILL CHALLENGE REPORT`, `SKILL GRADE REPORT`, `LIBRARIAN HANDOFF`, `SKILL PACKAGE REPORT`.
- **Distributiedoelen:** Antigravity (`plugin/`), Gemini Skills (`.zip` met POSIX `/`-paden), Gemini CLI (`-Target gemini-cli`), Claude Code (`-Target claude-code`), Gemini Gems en Claude Projects.

---

## 3. Versiebeheer & `.gitignore`-Hygiëne

- **Hoofdbranch:** `main`
- **Nooit committen:** `dist/`, `config.local.json`, `.data/`, `.env*` en runtime-logs.
- **Praxis-submodule:** `.governance/` is gepind op SemVer-tag (`v1.6.0`). Upgrade uitsluitend gecontroleerd via `git -C .governance fetch --tags && git -C .governance checkout vX.Y.Z`.
- **Windows Swarm-worktrees:** Maak vanuit tijdelijke `share`/`branch`-worktrees op Windows nooit directory junctions (`mklink /J`) naar gedeelde mappen; gebruik `workspace: "inherit"` waar gepast.
