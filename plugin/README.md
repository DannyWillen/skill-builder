# Skill Builder System (Antigravity Plugin)

Deze plugin bundelt **9 samenwerkende meta-skills** om individuele agent skills en volledige skill-suites te bedenken, op te bouwen, te valideren, te beoordelen en multi-platform te verpakken.

## Orchestratie (Startpunt)

- **`skill-caller`** — Het centrale startpunt: kiest de juiste pipeline, schakelt de onderstaande meta-skills in de juiste volgorde in en communiceert in de taal van de operator.

## De 8 Gespecialiseerde Meta-Skills

| Skill | Rol |
| :--- | :--- |
| **`skill-librarian`** | Inventariseert bestaande skills, detecteert overlap/redundantie en vindt hiaten (*gaps*). |
| **`skill-ideator`** | Toetst ideeën aan de *Necessity Test*, scoort ze en levert een `SKILL BRIEF` of gefaseerd `SKILL SUITE PROPOSAL` (MVP + Roadmap). |
| **`skill-interviewer`** | Haalt domeinkennis via toegankelijke vragen op bij de operator en vertaalt die naar een bevestigde `SKILL BRIEF`. |
| **`skill-architect`** | Vertaalt de brief naar een spec-conforme structuur (*progressive disclosure*, optioneel `{{KB_PATH}}` bij losgekoppelde kennisbank). |
| **`skill-tester`** | Valideert het *happy-path* gedrag via testscenario's. |
| **`skill-challenger`** | Voert *adversarial* stress-tests uit (randgevallen, ambiguïteit, regelconflicten, inter-skill conflicten). |
| **`skill-grader`** | Beoordeelt de skill op een 8-dimensie kwaliteitsrubric (A–F, *PUBLISH / REVISE / MAJOR REVISION*). |
| **`skill-packager`** | Verpakt afgewerkte skills in het gegeneraliseerde raamwerk (Antigravity-plugin + Gemini Gem / Claude Project / Claude Code bundels). |

## Zuiver *skill-driven*

Deze plugin bevat bewust **geen** altijd-aan `rules/AGENTS.md`, zodat andere projecten geen onnodige meta-skill-context meeslepen.
