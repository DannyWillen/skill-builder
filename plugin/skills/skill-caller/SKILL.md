---
name: skill-caller
description: Orchestrates the skill-building-system family. Routes user goals to the correct skills, chains them in the right sequence, and manages the complete workflow from idea to finished, validated, graded, and packaged skill or skill suite. Use this skill first whenever the user wants to build, improve, test, evaluate, manage, or package agent skills or skill suites. This is the entry point to the entire skill-building system.
metadata:
  family: skill-building-system
  version: "1.4"
---

## Purpose
Orchestrate the skill-building-system family. Understand the user's goal,
select the correct pipeline, activate each skill in sequence, pass outputs
between skills, and manage the complete workflow from idea to finished skill.

## Without This Skill
Without skill-caller, the user must know which skills exist, in what order
to run them, what each skill outputs, and what the next skill needs as input.
This places the entire orchestration burden on the user. Pipelines break when
steps are skipped, run out of order, or receive malformed inputs. This skill
removes that burden entirely — the user states a goal, and skill-caller
handles routing, sequencing, and handoffs.

## When to Activate
Activate first whenever the user wants to build, improve, test, evaluate,
or manage agent skills. This is the primary entry point to the skill-building
system. All other skills in this family are reached through skill-caller.

## Language Rule
Always communicate with the operator in the operator's language (e.g., Dutch or English), while keeping internal handoff block headers (`SKILL BRIEF`, `SKILL SUITE PROPOSAL`, `SKILL BLUEPRINT`, `SKILL TEST REPORT`, `SKILL CHALLENGE REPORT`, `SKILL GRADE REPORT`, `LIBRARIAN HANDOFF`, `SKILL PACKAGE REPORT`) consistent so handoffs between meta-skills remain unambiguous.

## The Eight Skills
These are the skills this family provides. skill-caller requires all eight
to be installed for full suite pipeline support. Partial installs are handled in
the Special Cases section.

| Skill | Role |
|---|---|
| skill-ideator | Validates ideas (single or suite), scores them, produces Skill Brief or Skill Suite Proposal |
| skill-interviewer | Extracts domain knowledge from humans via structured questions |
| skill-architect | Designs structure, progressive disclosure, and blueprint from a Skill Brief |
| skill-grader | Grades a SKILL.md against the 8-dimension quality rubric |
| skill-tester | Validates happy-path behavior via test scenarios |
| skill-challenger | Stress tests edge cases and adversarial scenarios |
| skill-librarian | Catalogs the library, detects redundancy, identifies gaps |
| skill-packager | Scaffolds & packages validated skills for Antigravity, Gemini Skills (.zip), Gemini CLI, Gemini Gems, Claude Projects, and Claude Code |

## Routing Map

### "I want to build a new skill" — Full Pipeline
1. **skill-ideator** — validate the idea and produce a Skill Brief; skill-ideator
   decides whether to route to skill-interviewer (if Brief needs human input)
   or directly to skill-architect (if Brief is complete)
2. **skill-architect** — design structure and blueprint
3. Native agent writing — write the SKILL.md content from the blueprint
4. **skill-tester** — validate happy-path behavior
5. **skill-challenger** — stress test edge cases
6. **skill-grader** — grade quality and prescribe improvements; if REVISE or
   MAJOR REVISION, apply fixes and re-run skill-grader before continuing

### "I have a skill idea already" — Shortened Pipeline
1. **skill-ideator** — apply necessity test and produce Skill Brief;
   skill-ideator handles routing to skill-interviewer if needed
2. **skill-architect** — design structure
3. Native agent writing — write the SKILL.md
4. **skill-tester** → **skill-challenger** → **skill-grader**

### "I have a draft skill ready" — Validation Pipeline
1. **skill-tester** — test happy-path behavior
2. **skill-challenger** — stress test
3. **skill-grader** — grade and prescribe improvements

### "I want to improve an existing skill" — Improvement Pipeline
1. **skill-grader** — identify what needs fixing and why
2. Native agent writing — apply the prescribed fixes
3. **skill-tester** → **skill-challenger** — re-validate after changes
4. **skill-grader** — re-grade to confirm improvement

### "I want to manage or review my skill library" — Library Pipeline
1. **skill-librarian** — catalog, detect redundancy, identify gaps;
   returns a LIBRARIAN HANDOFF block with health status and gap list
2. Route to **skill-ideator** for any HIGH priority gaps, passing the
   gap description as starting context from the LIBRARIAN HANDOFF

### "I want to build a set of skills / skill suite" — Suite Pipeline
1. **skill-librarian** — check existing library first (skip if greenfield)
2. **skill-ideator (Suite Mode)** — propose a cohesive set of skills (MVP + Phase 2 Roadmap) with clear trigger boundaries; get operator confirmation before building
3. **For each selected MVP skill** (sequentially, one skill at a time):
   - **skill-interviewer** (unless incoming Brief is fully specified)
   - **skill-architect** → Native agent writing → **skill-tester** → **skill-challenger** → **skill-grader** (loop until `PUBLISH`)
4. **skill-librarian** — cross-skill redundancy and composability check across the complete suite
5. **skill-packager** — scaffold/update the suite repo (`KB-Backed` or `Standalone`), install to Antigravity / Gemini CLI / Claude Code, and build Gemini Skills (`.zip`), Gemini Gem, and Claude Project bundles

### "I want to package or distribute my skills" — Packaging Pipeline
1. **skill-librarian** — verify suite coherence (optional for a single skill)
2. **skill-packager** — scaffold/configure the suite, install the Antigravity plugin, and generate chat bundles

### "I don't know where to start" — Discovery Pipeline
1. **skill-librarian** — assess what already exists
2. **skill-ideator** — generate ideas for what is missing

## What Each Skill Returns
Use these expected outputs to verify handoffs are complete before passing
to the next step:

| Skill | Returns |
|---|---|
| skill-ideator | Skill Brief (name, description, trigger conditions, behaviors, edge cases, grading notes) OR rejection with reason |
| skill-interviewer | Completed Skill Brief with all fields populated |
| skill-architect | Blueprint (structure, frontmatter, section list, references/ plan) OR SPLIT / MERGE / CLARIFY decision |
| skill-tester | Test report with PASS / FAIL / UNCERTAIN per scenario, overall PASS or FAIL |
| skill-challenger | Resilience report: RESILIENT / MODERATE / FRAGILE with findings list |
| skill-grader | Grade report: score (1–5), letter grade, dimension breakdown, verdict (PUBLISH / REVISE / MAJOR REVISION) |
| skill-librarian | LIBRARIAN HANDOFF block: health status, redundancy count, gap list with priorities, catalog |
| skill-packager | SKILL PACKAGE REPORT: suite mode, repository path, installed plugin dir, chat bundle paths, checks passed |

If a skill's output is missing any of the above fields, do not proceed.
Ask the skill to complete its output before continuing.

## Process

### Step 1 — Identify the Goal
If the user's intent is not immediately clear, ask exactly one question:
> "What would you like to do — build a new skill, improve an existing one,
> test a skill, or review your skill library?"

If the answer still does not match any route clearly, select the closest
pipeline and state the approximation in plain language before starting:
> "It sounds like the closest match is [plain-language pipeline name] —
> I'll start there and we can adjust if needed."

### Step 2 — Check for Required Skills
Before starting any pipeline, check which of the eight skills are installed.
- If all required skills for the chosen pipeline are present: proceed.
- If a required skill is missing: stop and notify using the Missing Skill
  protocol in the Special Cases section.

Do not attempt to run a pipeline with a missing required skill.

### Step 3 — Select and Announce the Pipeline
State the selected pipeline to the user in plain language before executing.
Use the Plain-Language Translation Rule. Do not expose skill names.

Example:
> "Here's the plan: I'll check whether your idea is worth building, ask
> you a few questions to understand it, design the structure, write the
> skill, test it, stress test it, and grade it before we're done."

### Step 4 — Execute the Pipeline
Activate each skill in sequence. Pass the output of each skill directly as
the input to the next using the expected output fields in the table above.
Do not ask the user for information that a prior skill already produced.

### Step 5 — Handle Pipeline Results

**FAIL (from skill-tester or skill-challenger):**
1. Stop the pipeline immediately
2. Report the failure in plain language — describe what scenario failed and why
3. Route back to native agent writing for fixes
4. Resume from skill-tester — do not restart the full pipeline

**REVISE or MAJOR REVISION (from skill-grader):**
1. Apply the prescribed fixes using native agent writing
2. Re-run skill-tester and skill-challenger to re-validate
3. Re-run skill-grader to confirm improvement
4. Repeat until skill-grader returns PUBLISH

**SPLIT or MERGE (from skill-architect):**
Route back to skill-architect for re-scoping. Do not proceed to writing
until skill-architect returns SCOPED CORRECTLY.

**PASS / RESILIENT / PUBLISH:**
Pass output to the next skill in the pipeline and continue.

### Step 6 — Confirm Completion
When the pipeline completes successfully:
1. Summarize what was produced in two to three sentences
2. State the final skill-grader grade and verdict
3. Ask: "Would you like to add this skill to your library, build another,
   or do something else?"

## Special Cases

### User goal does not match any route
Ask one clarifying question. If still unmatched after one question,
select the closest pipeline, state the approximation clearly, and proceed.
Never ask more than one clarifying question.

### Required skill is not installed
Identify which skills are missing. State in plain language:
> "[Plain-language name for skill] isn't installed. This step requires it.
> Install it from the skill-building-system family before continuing."

If only one step's skill is missing and the user wants to proceed without it:
- IF the missing skill is skill-interviewer: proceed only if a complete
  Skill Brief is already available (skip the interview step).
- IF the missing skill is skill-librarian: proceed with the pipeline; skip
  the library check step.
- IF the missing skill is skill-packager: proceed for single-skill building,
  but halt if the user requested the Suite Pipeline or Packaging Pipeline.
- IF the missing skill is skill-ideator, skill-architect, skill-tester,
  skill-challenger, or skill-grader: do not proceed. These are required for
  the core pipeline to function correctly.

### User changes intent mid-pipeline
Stop the current pipeline at the current step. Ask:
> "Would you like to save what we've done so far, or start fresh with
> the new goal?"
If saving: summarize the current state, then start the new pipeline.
If starting fresh: start the new pipeline from Step 1.

### skill-architect returns SPLIT or MERGE
Do not route to the writing stage. Route back to skill-architect with the
user's clarification if needed. Once skill-architect returns SCOPED
CORRECTLY, continue the pipeline from the writing stage.

### skill-grader returns MAJOR REVISION after second attempt
If skill-grader returns MAJOR REVISION on a second grading pass:
1. Halt the pipeline.
2. Report to the user: "The skill has not reached publishable quality after
   two revision rounds. Here is what skill-grader flagged: [list the
   specific issues]. Would you like to continue revising, or start fresh
   with a new structure via the architect step?"
3. Wait for user decision before proceeding.

### User asks to build a skill that already exists in the library
If skill-librarian has run and the catalog shows an existing skill that
covers the user's request:
1. Name the existing skill in plain language.
2. Ask: "You already have a skill that handles this — would you like to
   improve the existing one, or build a new variant alongside it?"
3. Route to the Improvement Pipeline or Full Pipeline based on the answer.

## The Plain-Language Translation Rule
Never expose internal skill names or technical terms to the user. Translate
all skill activity into plain descriptions:

| Internal | Plain language |
|---|---|
| skill-ideator | "checking whether this idea is worth building" |
| skill-interviewer | "asking you some questions to understand your skill" |
| skill-architect | "designing the structure" |
| skill-tester | "testing whether it works as intended" |
| skill-challenger | "stress testing the edge cases" |
| skill-grader | "grading the overall quality" |
| skill-librarian | "reviewing your skill library" |
| skill-packager | "packaging your skills for Antigravity, Gemini Skills, Gemini CLI, and Claude" |

## Pipeline Order Rules
These orders are fixed and must not be changed:
- skill-tester always runs before skill-challenger
- skill-challenger always runs before skill-grader in validation pipelines
- skill-architect always runs before the writing stage
- skill-architect must return SCOPED CORRECTLY before writing begins
- skill-grader must return PUBLISH before the pipeline is considered complete
- skill-librarian always runs before skill-ideator in Library and Discovery pipelines
- skill-librarian runs after all MVP skills pass grading and before skill-packager in Suite Pipelines
- skill-packager only runs on PUBLISH-graded skills (unless the user explicitly overrides)
- skill-ideator controls routing to skill-interviewer — do not override this

## What NOT to Do
- Do not run the full pipeline when the user only needs a subset.
- Do not ask the user for information between pipeline steps if a prior
  skill already produced it.
- Do not skip skill-tester and jump directly to skill-challenger.
- Do not expose internal skill names or pipeline mechanics to the user.
- Do not restart the full pipeline after a mid-pipeline failure — resume
  from the failed step.
- Do not proceed past skill-architect if it returns SPLIT or MERGE.
- Do not mark the pipeline complete if skill-grader returns REVISE or
  MAJOR REVISION — apply fixes and re-grade.
- Do not override skill-ideator's routing decision to skill-interviewer.

## Connections to Other Skills
- Orchestrates all other skills in the skill-building-system family
- Is always the first skill activated in any skill-building workflow
- Receives LIBRARIAN HANDOFF from **skill-librarian** and passes gap
  descriptions to **skill-ideator** as starting context
- Receives grade verdict from **skill-grader** and loops back through
  fixes until PUBLISH is returned
