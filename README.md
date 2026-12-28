# Skill Builder System — Meta-Skills, Raamwerk & Multi-Platform Distributie

Een intelligent **meta-skill systeem** dat een operator begeleidt bij het voorstellen, ontwerpen, opbouwen, valideren, beoordelen en multi-platform verpakken van herbruikbare **agent skills** en complete **skill-suites**.

Dit project combineert twee bouwstenen:
1. De **meta-skill familie (`skill-building-system`)** — uitgebreid van 8 naar **9 samenwerkende skills**, met ondersteuning voor zowel losse skills als volledige *suites* (MVP + Roadmap).
2. Een **gegeneraliseerde versie van het raamwerk uit `vdab-dna-stakeholder-engagement-skills`** — het *Thin Skills, Optional Decoupled Knowledge Base*-patroon, declaratieve `config.json`, `{{KB_PATH}}`-placeholderresolutie, Antigravity-pluginverpakking en export-bundels voor Gemini Gems, Claude Projects en Claude Code.

---

## Hoe de 9 Meta-Skills Samenwerken

**`skill-caller`** is altijd het startpunt. De operator beschrijft zijn doel in gewone taal; `skill-caller` kiest de juiste pipeline, communiceert in de taal van de operator en bewaakt de volgorde en *handoffs* tussen de 8 gespecialiseerde skills.

```mermaid
flowchart LR
    OP["Operator-input"] --> SC["skill-caller (Orchestrator)"]
    SC --> LIB["skill-librarian (Catalog / Gaps / Redundancy)"]
    LIB --> IDE["skill-ideator (Necessity Test + Brief / Suite Proposal)"]
    IDE --> INT["skill-interviewer (Domeinkennis ophalen)"]
    INT --> ARC["skill-architect (Blueprint + Progressive Disclosure)"]
    IDE -->|"Volledige Brief"| ARC
    ARC --> WRT["Agent schrijft SKILL.md"]
    WRT --> TST["skill-tester (Happy path)"]
    TST -->|"PASS"| CHL["skill-challenger (Edge cases & stress test)"]
    TST -->|"FAIL/PARTIAL"| WRT
    CHL -->|"RESILIENT/MODERATE"| GRD["skill-grader (8-dimensie rubric A-F)"]
    CHL -->|"CRITICAL"| WRT
    GRD -->|"REVISE / MAJOR"| WRT
    GRD -->|"PUBLISH"| LIB2["skill-librarian (Suite-check)"]
    LIB2 --> PKG["skill-packager (Plugin + Chat Bundles)"]
```

| Meta-skill | Rol | Belangrijkste output |
| :--- | :--- | :--- |
| **`skill-caller`** | Orchestrator & startpunt (kiest pipeline, vertaalt jargon) | Gekozen route & doorlopende begeleiding |
| **`skill-librarian`** | Inventariseert bestaande bibliotheek, detecteert overlap & gaps | `LIBRARIAN HANDOFF` |
| **`skill-ideator`** | *Single-Skill* of *Suite Mode*: past *Necessity Test* toe & scoort (Impact + Feasibility) | `SKILL BRIEF` of `SKILL SUITE PROPOSAL` |
| **`skill-interviewer`** | Stelt gerichte vragen in mensentaal (één per beurt) | Bevestigde `SKILL BRIEF` |
| **`skill-architect`** | Ontwerpt structuur, naming, frontmatter, *progressive disclosure* & optioneel `{{KB_PATH}}` | `SKILL BLUEPRINT` (`SCOPED CORRECTLY` / `SPLIT` / `MERGE`) |
| **`skill-tester`** | Test *happy-path* scenario's voor elke grote claim | `SKILL TEST REPORT` (`PASS` / `PARTIAL` / `FAIL`) |
| **`skill-challenger`** | Stress-test randgevallen, ambiguïteit, regel- & inter-skill conflicten | `SKILL CHALLENGE REPORT` (`RESILIENT` / `MODERATE` / `FRAGILE`) |
| **`skill-grader`** | Beoordeelt 8 kwaliteitsdimensies (1–5) en kent een letterscore toe | `SKILL GRADE REPORT` (`PUBLISH` / `REVISE` / `MAJOR REVISION`) |
| **`skill-packager`** | Scaffoldt & verpakt goedgekeurde skills met het gegeneraliseerde raamwerk | `SKILL PACKAGE REPORT` + geïnstalleerde plugin + `dist/` |

### Beschikbare Pipelines in `skill-caller`

- **Suite Pipeline** *(nieuwe set van skills)*: `librarian` → `ideator (Suite Mode)` → per MVP-skill (`interviewer` → `architect` → schrijven → `tester` → `challenger` → `grader`) → `librarian` → `packager`.
- **Full / Shortened Pipeline** *(één nieuwe skill)*: `ideator` → (`interviewer`) → `architect` → schrijven → `tester` → `challenger` → `grader`.
- **Validation Pipeline** *(concept-skill testen)*: `tester` → `challenger` → `grader`.
- **Improvement Pipeline** *(bestaande skill verbeteren)*: `grader` → fixes → `tester` → `challenger` → `grader`.
- **Library / Discovery Pipeline** *(bibliotheek auditen)*: `librarian` → (`ideator`).
- **Packaging Pipeline** *(afgewerkte skills distribueren)*: (`librarian`) → `packager`.

---

## Architectuur: Gegeneraliseerd uit `vdab-dna-stakeholder-engagement-skills`

De projectstructuur volgt bewust dezelfde principes, maar is volledig **declaratief en domein-onafhankelijk** gemaakt:

- **Twee ondersteunde modi via `config.json`:**
  1. **KB-Backed Mode** (`knowledgeBasePath: "../mijn-kennisbank"`): dunne skills die live lezen uit een externe SSoT-kennisbank via `{{KB_PATH}}/relatief/pad.md`.
  2. **Standalone Mode** (`knowledgeBasePath: null`): alle referenties zitten in `references/` binnen de skills zelf (zoals `skill-builder` zelf).
- **Geen hardcoded machinepaden in `plugin/`:** `scripts/Resolve-Config.ps1` lost `knowledgeBasePath` op in voorrangsvolgorde: `-KnowledgeBasePath` > `$env:<envVarName>` > `config.local.json` > `config.json`.
- **Zuiver *skill-driven* plugin:** geen altijd-aan `plugin/rules/AGENTS.md`.
- **Declaratieve export (incl. Gemini Skills `.zip`):** `scripts/build-chat-bundles.ps1` bouwt naast chat-bundels ook uploadklare `.zip`-pakketten in `dist/gemini-skills/` (POSIX-paden, volledige `SKILL.md` incl. frontmatter, en zowel lokale `references/` als gerefereerde `{{KB_PATH}}/...`-bestanden gekopieerd onder `references/`).
- **Multi-target CLI-installatie:** `scripts/install-agy-plugin.ps1` ondersteunt `-Target antigravity | gemini-cli | claude-code` (en `-SkillsOnly` / `-TargetDir`). Bij `gemini-cli` en `claude-code` worden andere, niet-gerelateerde skills in de doelmap nooit verwijderd.
- **UTF-8 zonder BOM:** consistent in alle PowerShell-scripts (compatibel met Windows PowerShell 5.1 en `pwsh`).

---

## Projectstructuur

```text
skill-builder/
├── config.json                  # Declaratieve configuratie (standalone)
├── AGENTS.md                    # Dev-regels (niet meegeleverd in plugin)
├── README.md                    # Deze gids
├── ROADMAP.md                   # Gerealiseerde MVP & geplande uitbreidingen
├── plugin/
│   ├── plugin.json              # Antigravity-plugin manifest
│   ├── README.md                # Overzicht van de 9 meta-skills
│   └── skills/                  # De 9 meta-skills (SSoT)
├── scripts/
│   ├── Resolve-Config.ps1       # Gedeelde UTF-8, config- & placeholder-helper
│   ├── install-agy-plugin.ps1   # Multi-target installer (antigravity, gemini-cli, claude-code)
│   ├── build-chat-bundles.ps1   # Bouwt dist/ (.zip Gemini Skills, Gems & Claude Projects)
│   └── New-SkillSuite.ps1       # Scaffolder voor nieuwe skill-suite repo's
├── templates/                   # Sjablonen gebruikt door New-SkillSuite.ps1
└── dist/                        # Gegenereerde export-bundels (in .gitignore)
```

---

## Gebruik

### 1. `skill-builder` zelf installeren & bundelen

```powershell
# Antigravity-plugin installeren / bijwerken
.\scripts\install-agy-plugin.ps1

# Export-bundels bouwen voor Gemini Gems & Claude Projects
.\scripts\build-chat-bundles.ps1
```

### 2. Een nieuwe Skill Suite repo opzetten (`New-SkillSuite.ps1`)

**Standalone suite:**
```powershell
.\scripts\New-SkillSuite.ps1 `
  -OutputDir "C:\Data\R&D_AI\mijn-skills" `
  -PluginName "mijn-skills" `
  -DisplayName "Mijn Skills Suite" `
  -Description "Taakgerichte skills voor mijn workflow."
```

**KB-Backed suite (met losgekoppelde kennisbank):**
```powershell
.\scripts\New-SkillSuite.ps1 `
  -OutputDir "C:\Data\R&D_AI\mijn-domein-skills" `
  -PluginName "mijn-domein" `
  -DisplayName "Mijn Domein Skills" `
  -Description "Skills bovenop de losgekoppelde domeinkennisbank." `
  -KnowledgeBasePath "../mijn-domein-kennisbank"
```

Optioneel kun je `-EnvVarName`, `-Force` of bij installatie `-KnowledgeBasePath` en `-TargetDir` (bv. voor Claude Code) meegeven.

### 3. Gebruik per doelplatform
- **Antigravity:** `.\scripts\install-agy-plugin.ps1` → installeert in `%USERPROFILE%\.gemini\config\plugins\<pluginName>`.
- **Gemini Skills (`.zip` — Gemini App / Workspace / Enterprise):** `.\scripts\build-chat-bundles.ps1` → upload `dist/gemini-skills/<skill-name>.zip` via **Customize → Skills → Import / Upload** (bevat root `SKILL.md` incl. YAML-frontmatter + gebundelde lokale en KB-`references/` met POSIX `/`-paden).
- **Gemini CLI (lokaal):** `.\scripts\install-agy-plugin.ps1 -Target gemini-cli` → installeert veilig in `%USERPROFILE%\.gemini\skills\<skill-name>\` (andere skills blijven behouden; optioneel `-TargetDir`).
- **Gemini Gems *(legacy / compatibel)*:** upload de bestanden uit `dist/knowledge-pack/` en plak `dist/gemini-gem/gem-instructies-alles-in-een.md` (of een losse skill uit `dist/gemini-gem/per-skill/`).
- **Claude Projects:** upload dezelfde `dist/knowledge-pack/`-bestanden en plak `dist/claude-project/claude-project-instructions.md`.
- **Claude Code:** `.\scripts\install-agy-plugin.ps1 -Target claude-code` → installeert veilig in `%USERPROFILE%\.claude\skills\<skill-name>\` (andere skills blijven behouden; optioneel `-TargetDir`).

Geplande uitbreidingen staan in [ROADMAP.md](ROADMAP.md).

---

## Governance (`Praxis Hub`)

Deze repository is aangesloten op de centrale [Praxis](https://github.com/DannyWillen/praxis) Hub (`~/.praxis`, ADR-0006) als pure meta-skill & PowerShell CLI-bibliotheek (zonder web-UI of server-deployment).

- **Actieve Praxis-modules ([.agents/plugins.json](.agents/plugins.json)):** `praxis-core` en `praxis-qa-gates`.
- **Dispatcher-configuratie:** [.agents/praxis.yaml](.agents/praxis.yaml) (item-prefix `SB`, tag-prefix `sb`, globale CLI `praxis-dispatch`).
- **Backlog & regressieregister:** [specs/work-items/BACKLOG.md](specs/work-items/BACKLOG.md) en [tests/regression/README.md](tests/regression/README.md).

```powershell
# Governance-status & lock inspecteren
praxis-dispatch --repo-root . status

# Governance-setup strikt valideren
praxis-dispatch doctor --repo-root . --strict

# Impact-gebaseerde verificatiepoorten bepalen
praxis-dispatch --repo-root . select-verification

# Volledige regressie- & smoke-testsuite (REG-001..REG-004) draaien
pwsh -NoProfile -File scripts/Test-SkillBuilder.ps1
```
