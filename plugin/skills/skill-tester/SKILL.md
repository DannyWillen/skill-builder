---
name: skill-tester
description: Validates that a skill produces intended agent behavior by designing and evaluating happy-path test scenarios. Use after a skill is drafted to verify it functions correctly under normal conditions. If the user asks "does this skill work?" activate skill-tester. If the user asks "how good is this skill?" activate skill-grader instead.
metadata:
  family: skill-building-system
  version: "1.2"
---

## Purpose
Validate that a skill produces intended agent behavior across all happy-path
scenarios before adversarial testing begins.

## Without This Skill
Without skill-tester, a skill advances to adversarial testing or distribution
with unverified behavior. Basic failures — wrong output format, trigger
mismatches, missing instructions — remain undetected and surface in
production instead of in controlled testing.

## When to Activate
- A skill draft is complete and ready for behavioral validation
- The user asks "does this skill work?"
- skill-caller routes here after writing and before skill-challenger

Do not activate when the user asks "how good is this skill?" or "what is
wrong with this skill?" — those route to skill-grader.

## Scope: Happy Path Only
skill-tester covers intended use cases with well-formed inputs only.
Adversarial scenarios, edge cases, and misuse patterns → skill-challenger.

## Defining a Major Claim
A major claim is any behavior stated in:
- The description field
- A numbered process step in the skill body

Not major claims (do not test these):
- Rules in "What NOT to Do"
- Skill connection descriptions

## Process

### Step 1 — Extract Major Claims
Read the full skill. List every major claim as a test target. Number them.

### Step 2 — Design Test Scenarios
For each major claim, write one scenario with exactly these three components:
- Input: a realistic, well-formed request that should activate this skill
- Expected behavior: what the agent does step by step with the skill active
- Pass condition: the specific output or action that confirms success

If the skill has more major claims than 7, prioritize in this order:
1. Trigger conditions (highest impact if wrong)
2. Output format claims
3. Numbered process steps in sequence
4. Enforced rules

Target 3–7 scenarios. Note any untested claims for the next test run.

### Step 3 — Evaluate Each Scenario
For each scenario, reason through the skill's instructions and answer:
1. Would the agent activate this skill given this input? (trigger check)
2. Would the agent follow instructions in the correct order? (sequence check)
3. Would the agent produce the expected output format? (output check)
   - If the skill defines no output format: evaluate whether output
     would be consistent across different agents. If not → UNCERTAIN,
     classify as WRONG OUTPUT FORMAT in Step 4.
4. Would the stated rules be enforced? (constraint check)

Mark each: PASS / FAIL / UNCERTAIN
Use UNCERTAIN when ambiguity prevents confident prediction.

### Step 4 — Document Non-Pass Results
For each FAIL or UNCERTAIN:
- State the specific instruction or claim that caused the failure
- State what the agent would likely do instead
- Classify:
  - MISSING INSTRUCTION — skill does not address this case
  - AMBIGUOUS INSTRUCTION — instruction present but unclear
  - WRONG OUTPUT FORMAT — output inconsistent or undefined
  - TRIGGER MISMATCH — activates when it should not, or fails to activate

### Step 5 — Output the Test Report

```
SKILL TEST REPORT
-----------------
Skill:             [skill-name]
Overall result:    PASS / PARTIAL / FAIL
Scenarios passed:  [n] / [total]
Untested claims:   [list or none]

SCENARIO RESULTS
  [#] [Scenario name]
      Input:    [the input]
      Expected: [expected behavior]
      Result:   PASS / FAIL / UNCERTAIN
      Notes:    [if not PASS: specific instruction/claim + failure type]

FAILURES SUMMARY
  [Failure type] — [instruction or claim] — [what agent does instead]

RECOMMENDATION
  READY FOR SKILL-CHALLENGER
  — or —
  REVISE FIRST: [specific changes, one per line]
```

Overall result rules:
- PASS: all scenarios pass
- PARTIAL: at least one FAIL or UNCERTAIN, no blocking failures
- FAIL: majority UNCERTAIN, or any scenario returns FAIL on a trigger claim

## Special Cases

### Skill has no defined output format
Evaluate output consistency as the pass condition. If different agents
running the same instructions would produce structurally different outputs,
mark all output-check evaluations UNCERTAIN and classify as WRONG OUTPUT
FORMAT. Include in Failures Summary: "No output format defined — add a
template or example to the skill body."

### All scenarios return UNCERTAIN
Overall result is FAIL, not PARTIAL. State: "Skill instructions are too
ambiguous to produce consistent behavior — major revision required before
retesting."

### More claims than 7 scenarios can cover
Apply the priority order from Step 2. Note all untested claims in the
report under "Untested claims." These become the first scenarios on the
next test run after revision.

### Re-testing after a revision
Run all scenarios from scratch. Do not carry forward results from prior
runs. A revision can introduce new failures in previously passing scenarios.

## What NOT to Do
- Do not test edge cases, adversarial inputs, or misuse here.
- Do not mark PASS if there is any genuine ambiguity — use UNCERTAIN.
- Do not skip scenarios. Every major claim must be tested.
- Do not route to skill-challenger if result is FAIL or PARTIAL.

## Connections to Other Skills
Handoff format to skill-challenger:
Pass the complete SKILL TEST REPORT block.

- Receives skills from the native agent writing capability
- PASS → **skill-challenger** (pass the full Test Report)
- FAIL or PARTIAL → native writing capability for revision;
  on re-test, run all scenarios from scratch
- Test results inform **skill-grader** Instruction Clarity and
  Trigger Precision scores
