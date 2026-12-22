---
name: skill-challenger
description: Stress tests a skill by generating adversarial scenarios, edge cases, misuse patterns, rule conflicts, and inter-skill conflicts. Finds every failure mode happy-path testing missed. Use after skill-tester passes AND before a skill is graded or distributed. Do not run before skill-tester has returned a PASS result.
metadata:
  family: skill-building-system
  version: "1.2"
---

## Purpose
Find every way a skill can fail that happy-path testing did not surface.
Generate and evaluate adversarial scenarios across five categories.

## Without This Skill
Without skill-challenger, only intended use cases are tested. Edge cases,
boundary conditions, rule conflicts, and inter-skill interference remain
undetected. Skills distributed without adversarial testing fail on real
user inputs that differ from the ideal scenario the author imagined.

## When to Activate
- skill-tester has returned a PASS result
- The user asks "where does this skill break?" or "what are its limits?"
- A skill is being prepared for distribution AND skill-tester has already passed
- skill-caller routes here after skill-tester returns PASS

Do not run before skill-tester passes. Fix happy-path failures first.

## The Five Challenge Categories

### Category 1: Boundary Conditions
- What is the minimum valid input? Does the skill handle it without breaking?
- What is the maximum or most complex valid input? Does it degrade gracefully?
- What input sits just inside the trigger boundary? Just outside it?

### Category 2: Ambiguous Inputs
- What if the input partially matches the trigger but is not a clean fit?
- What if required information is missing from the input?
- What if the input is valid but could be interpreted multiple ways?

### Category 3: Misuse Scenarios
- What if a user invokes the skill for the wrong purpose?
- What if the skill activates when it should not?
- What if the user provides inputs in an unexpected order or format?

### Category 4: Rule Stress Tests
Test every explicit "always do" and "never do" rule in the skill.
- Design a scenario where following a rule produces a bad outcome.
- Design a scenario where two rules in the same skill conflict.
- Design a scenario where a rule is under-specified and the agent guesses.

If the skill has no explicit always/never rules: skip Category 4. Note:
"No explicit rules found — Category 4 skipped." Generate 3 additional
challenges distributed across the remaining categories to maintain 10 total.

### Category 5: Inter-Skill Conflicts
- Does this skill duplicate instructions from another skill?
- Does this skill contradict instructions from another active skill?
- When both this and another skill are relevant, which takes precedence?

For Category 5: request the skill catalog from skill-librarian if available.
If no library is available, generate hypothetical conflicts based on this
skill's trigger conditions. Mark each such challenge HYPOTHETICAL.

## Process

### Step 1 — Read Full Skill and Prior Test Report
Read the skill package and the skill-tester report. Note what was already
tested to avoid redundancy. If the tester report is absent: note it, proceed,
and add a WARNING to the final report header.

### Step 2 — Generate Challenges
Produce at least 2 challenges per applicable category (minimum 10 total).
For each challenge state:
- Category: [1–5]
- Scenario: the specific input or situation
- Predicted failure: what might go wrong

### Step 3 — Evaluate Each Challenge
For each challenge:
- Does the skill address this case explicitly?
- If not, what would the agent do by default?
- Is that default behavior acceptable?

Mark each: HANDLED / UNHANDLED / PARTIALLY HANDLED

### Step 4 — Classify Unhandled Cases
- CRITICAL: skill produces clearly wrong or harmful output
- SIGNIFICANT: skill produces inconsistent or unreliable output
- MINOR: skill produces suboptimal but acceptable output

When in doubt, apply the more conservative classification.

### Step 5 — Assign Resilience Rating
- RESILIENT: 0 CRITICAL, 0–1 SIGNIFICANT
- MODERATE: 0 CRITICAL, 2–3 SIGNIFICANT
- FRAGILE: 1+ CRITICAL, or 4+ SIGNIFICANT

### Step 6 — Output the Challenge Report

```
SKILL CHALLENGE REPORT
----------------------
Skill:                [skill-name]
Tester report:        PRESENT / ABSENT
Overall resilience:   RESILIENT / MODERATE / FRAGILE
Critical failures:    [n]
Significant failures: [n]
Minor failures:       [n]

CHALLENGE RESULTS
  [#] [Category] — [scenario] [HYPOTHETICAL if applicable]
      Predicted failure: [what might go wrong]
      Result:            HANDLED / UNHANDLED / PARTIALLY HANDLED
      Severity:          CRITICAL / SIGNIFICANT / MINOR / N/A
      Fix needed:        [specific instruction or rule to add]

CRITICAL ISSUES (resolve before distribution — re-run tester and challenger)
  [numbered list]

SIGNIFICANT ISSUES (resolve before distribution — re-run challenger only)
  [numbered list]

RECOMMENDED ADDITIONS TO SKILL
  [specific additions]

OVERALL RECOMMENDATION
  READY FOR SKILL-GRADER
  — or —
  REVISE FIRST: [specific changes required]
```

## Special Cases

### Skill has no explicit rules — Category 4 empty
Skip Category 4. Note in report. Generate 3 extra challenges in remaining
categories to maintain the 10-challenge minimum.

### No library available — Category 5 hypothetical
Generate Category 5 challenges from the skill's trigger conditions.
Mark all as HYPOTHETICAL. Note: "No library available — inter-skill
conflicts are hypothetical."

### skill-tester report is missing
Proceed. Add to report header: "WARNING: skill-tester report not provided.
Happy-path validation unconfirmed. Run skill-tester before distribution
regardless of this report's outcome."

### Conflicting severity classifications
Apply the most conservative rating. CRITICAL over SIGNIFICANT, SIGNIFICANT
over MINOR. When in doubt, rate more severely.

## What NOT to Do
- Do not run before skill-tester passes.
- Do not classify every unhandled case as CRITICAL — reserve for genuinely
  wrong or harmful outputs.
- Do not generate redundant challenges. Each must test something distinct.
- Do not recommend READY FOR SKILL-GRADER with unresolved CRITICAL issues.
- Do not route SIGNIFICANT failures through skill-tester. Fix and re-run
  skill-challenger only.

## Connections to Other Skills
Handoff format to skill-grader:
Pass the complete SKILL CHALLENGE REPORT block alongside the SKILL TEST
REPORT from skill-tester.

- Runs after **skill-tester** returns PASS
- For Category 5, request skill catalog from **skill-librarian**
- CRITICAL findings → native writing → re-run skill-tester then skill-challenger
- SIGNIFICANT findings → native writing → re-run skill-challenger only
- Final report informs **skill-grader** Edge Case Coverage and Composability
