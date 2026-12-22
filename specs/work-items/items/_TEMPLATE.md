# SB-XXX — <Titel>

> Maak dit bestand aan via `praxis-dispatch create-item --title "..."` op `specs/work-items/items/SB-XXX/spec.md`. Status en prioriteit leven uitsluitend in [BACKLOG.md](../../BACKLOG.md) (Single Source of Truth).

- **Afhankelijk van:** geen (of `SB-XXX`)
- **Werkitem-profiel:** `Licht` | `Standaard` | `Volledig`
- **Na oplevering (UAT-doorstroom):** `wacht-op-uat` | `doorzetten-na-uat`
- **Regressietest (indien van toepassing):** `REG-XXX` (of n.v.t.)
- **Overige bijlagen (optioneel):** geen

## 1. Doel, Scope & Uitgewerkte Requirements

- **Doel & gebruikerswaarde:** Beschrijf kort het probleem en de gewenste uitkomst.
- **Binnen / buiten scope:** Maak expliciet wat wel en niet in dit item meegaat.
- **Requirements / beslissingen / randgevallen:**
  - Requirement 1

## 2. Gekozen ontwerp / aanpak

- **Impact op meta-skills (`plugin/skills/`), scripts (`scripts/`), templates (`templates/`) of `config.json`:** *beschrijf kort*
- **Afgevallen opties (kort):** *—*

## 3. Actieve Fasen & Doelrollen

- **Domeinbouwer(s):** `...` *(bij `Licht` precies `1` bouwer)*
- **Onafhankelijke verificatie:** `verifier` *(altijd verplicht)*
- **Conditionele / profielrollen:** `regression-tester`, `technical-writer`, optionele `monitor` / observers volgens `workflow.observers`

## 4. Acceptatiecriteria & Definition of Done

- [ ] Functioneel criterium 1
- [ ] Alle `plugin/skills/*/SKILL.md` blijven `< 400` regels en `plugin/plugin.json` + `config.json` zijn valide
- [ ] `scripts/Test-SkillBuilder.ps1` (`REG-001`..`REG-004`), `install-agy-plugin.ps1` en `build-chat-bundles.ps1` zijn groen
- [ ] Documentatie (`README.md`, `ROADMAP.md`, `tests/regression/README.md`) bijgewerkt waar relevant

## 5. Acceptatietest (UAT)

- **Oplevering (datum / commit):** —
- **Teststappen voor gebruiker:**
  - [ ] Stap 1
- **Retrospectieve (indien observers actief):**
  - [ ] Fase 6 Werkitem-Retrospectieve doorlopen (`observe-checkpoint <ID> --checkpoint retro`)
- **Bevindingen gebruiker:** —
