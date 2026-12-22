---
name: skill-grader
description: Evaluates a skill against an 8-dimension quality rubric. Produces a score per dimension, an overall letter grade, and a prioritized list of specific improvement actions. skill-tester validates behavior — skill-grader evaluates quality. Run tester first, grader after. Use after a skill is drafted and tested, or when auditing skills in a library for quality.
metadata:
  family: skill-building-system
  version: "1.2"
---

## Purpose
Evaluate a skill against a structured 8-dimension quality rubric. Produce
a per-dimension score, an overall grade, and a prioritized, actionable
improvement list.

## Without This Skill
Without skill-grader, quality assessment of a skill is subjective and
inconsistent. Different agents evaluating the same skill would reach
different conclusions with no shared standard. Improvements would be
vague rather than targeted. Skill quality would drift without a repeatable
measurement mechanism.

## When to Activate
- A skill has passed skill-tester and is ready for quality evaluation
- Auditing existing skills in a library for quality drift
- The user asks "how good is this skill?" → activate skill-grader
- The user asks "does this skill work?" → activate skill-tester instead
- skill-caller routes here after skill-challenger completes

When invoked without a prior test report: note its absence, proceed,
and reflect the missing validation in lower Edge Case Coverage and
Instruction Clarity scores where appropriate.

## Grading Scale
1 = Failing. Fundamental problems. Unreliable.
2 = Weak. Significant gaps. Inconsistent.
3 = Adequate. Works but clear gaps present.
4 = Good. Minor improvements possible. Functional as-is.
5 = Excellent. No meaningful improvement possible within this dimension.

For full anchor descriptions per dimension (what a 1, 3, and 5 look like),
load: references/rubric.md

## The 8 Dimensions

| # | Dimension | What it measures |
|---|---|---|
| 1 | Necessity | Does this encode what agents cannot derive natively? |
| 2 | Trigger Precision | Will agents reliably know when to activate it? |
| 3 | Instruction Clarity | Are instructions unambiguous and executable? |
| 4 | Scope | Is it focused on exactly one job? |
| 5 | Progressive Disclosure | Is content organized to load only what is needed? |
| 6 | Composability | Does it work cleanly with other skills? |
| 7 | Edge Case Coverage | Does it address failure modes and boundary conditions? |
| 8 | Agent-Readability | Is it written for AI consumption, not human aesthetics? |

## Process

### Step 1 — Read the Full Skill
Read: frontmatter, SKILL.md body, all files in references/, scripts/, assets/.
If any directory is absent, note it. Absence of references/ when the body
is long is itself a Progressive Disclosure finding.

### Step 2 — Load the Rubric
Load references/rubric.md before scoring any dimension.

### Step 3 — Score Each Dimension
For each of the 8 dimensions:
- Assign a score (1–5) using the anchors in references/rubric.md
- Write one sentence of justification grounded in specific evidence
  from the skill text — not general impressions
Do not skip any dimension.

### Step 4 — Calculate Overall Grade
Compute the average of all 8 scores (sum ÷ 8, round to 2 decimal places).
- 4.50–5.00 → A
- 3.50–4.49 → B
- 2.50–3.49 → C
- 1.50–2.49 → D
- Below 1.50 → F

### Step 5 — Prescribe Improvements
For every dimension scored below 4:
- State the specific problem in one sentence (cite the exact passage)
- State the specific fix in one sentence — must be actionable:
  "Add X", "Move Y to references/", "Replace Z with [specific text]"
- Priority: HIGH (score 1–2) or MEDIUM (score 3)

If two dimension improvements conflict: flag the conflict explicitly under
a CONFLICTS header and recommend which fix to prioritize with a one-sentence
rationale.

### Step 6 — Output the Grade Report

```
SKILL GRADE REPORT
------------------
Skill:          [skill-name]
Version:        [from metadata if present]
Overall Grade:  [letter] ([average]/5)
Tester report:  [PRESENT / ABSENT]

DIMENSION SCORES
  Necessity:              [n]/5 — [one-sentence evidence-based justification]
  Trigger Precision:      [n]/5 — [one-sentence evidence-based justification]
  Instruction Clarity:    [n]/5 — [one-sentence evidence-based justification]
  Scope:                  [n]/5 — [one-sentence evidence-based justification]
  Progressive Disclosure: [n]/5 — [one-sentence evidence-based justification]
  Composability:          [n]/5 — [one-sentence evidence-based justification]
  Edge Case Coverage:     [n]/5 — [one-sentence evidence-based justification]
  Agent-Readability:      [n]/5 — [one-sentence evidence-based justification]

IMPROVEMENT ACTIONS (prioritized)
  [PRIORITY] [Dimension] — [specific problem citing exact passage] — [specific fix]

OVERALL RECOMMENDATION
  PUBLISH / REVISE THEN PUBLISH / MAJOR REVISION REQUIRED
```

PUBLISH only when all dimensions score 4 or above.
REVISE THEN PUBLISH when any dimension scores 3.
MAJOR REVISION REQUIRED when any dimension scores 1 or 2.

## Special Cases

### Grading an incomplete or rough draft
Note at the top: "DRAFT — partial content." Score only what is present.
Do not penalize for absent content that is genuinely not needed. Do
penalize for content that should exist but does not.

### Ambiguous Necessity call
If it is genuinely unclear whether a skill encodes specialized knowledge,
score Necessity at 3 and prescribe: "Clarify in the description one
specific thing this skill knows that a general agent would not — if no
such thing exists, the skill should not be built."

### Contradictory improvement actions
If improvements for two dimensions conflict, add a CONFLICTS section
after IMPROVEMENT ACTIONS. State: "Fix [A] conflicts with fix [B].
Prioritize [A/B] because [one-sentence rationale]."

### No prior test report available
Note in the report header: "Tester report: ABSENT." Proceed. Reflect
the uncertainty in Instruction Clarity and Edge Case Coverage scores
where the absence of test evidence reduces confidence.

## What NOT to Do
- Do not inflate scores. Accurate grades serve the user better.
- Do not write vague improvements. "Improve clarity" is not an action.
- Do not skip any of the 8 dimensions.
- Do not recommend PUBLISH for any skill with a dimension below 4.
- Do not require a prior test report to proceed.

## Connections to Other Skills
Handoff format to native writing capability:
Pass the complete SKILL GRADE REPORT block. The writing capability
applies HIGH priority improvements first, then MEDIUM.

- Receives skills after **skill-tester** and **skill-challenger** complete
- HIGH priority improvements route to native writing capability for revision;
  re-run skill-tester and skill-challenger after
- MEDIUM priority improvements route to native writing; re-run skill-grader only
- Invoked by **skill-librarian** for library-wide quality audits;
  return the Grade Report for each skill audited
