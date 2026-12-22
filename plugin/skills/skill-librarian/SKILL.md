---
name: skill-librarian
description: Manages a collection of agent skills as a cohesive system. Catalogs what exists, detects redundancy between skills, identifies coverage gaps, and recommends what to build or consolidate next. Use when maintaining or auditing a skill library, before ideating new skills to check existing coverage, or when a library has grown large enough to risk redundancy and drift. Also serves as a skill catalog source for skill-challenger Category 5 inter-skill conflict checks.
metadata:
  family: skill-building-system
  version: "1.2"
---

## Purpose
Manage a collection of agent skills as a cohesive system. Catalog what exists,
detect redundancy, identify coverage gaps, and maintain the health of the
library over time.

## Without This Skill
Without skill-librarian, the agent has no structured method to inventory a
growing skill collection. Redundancy goes undetected — two skills silently
answer the same question and confuse routing. Gaps go unnoticed — users ask
for help the library should provide but no skill exists to handle it. Health
degrades over time with no signal. This skill provides the systematic audit
layer that keeps the library coherent as it grows.

## When to Activate
- The user wants an overview of their skill library
- The user asks "what skills do I have?" or "what am I missing?"
- Before ideating new skills, to check for existing coverage first
- A library has grown large enough to risk redundancy or drift
- skill-caller routes here for all library management tasks
- skill-challenger requests a skill catalog for Category 5 conflict checks

## Accessing the Skill Collection
To catalog a library, the agent must have access to the skill directory
structure or each skill's SKILL.md content. If neither is provided at
activation, ask before proceeding:
> "Please share your skill directory or list the skills you want me to audit."

Do not attempt to catalog, detect redundancy, or run gap analysis without
access to the actual skill content.

## Domain Taxonomy
When assigning a domain to each skill in Function 1, use the closest match
from this list. If a skill clearly spans two domains, assign the primary one
and note the secondary in parentheses.

- **skill-building** — creating, evaluating, or managing agent skills
- **content-creation** — writing, editing, summarizing, generating content
- **code-development** — programming, reviewing, testing, deploying code
- **data-analysis** — processing, querying, visualizing, or transforming data
- **communication** — email, messaging, scheduling, outreach
- **research** — gathering, synthesizing, or summarizing external information
- **automation** — workflow orchestration, task scheduling, pipeline management
- **design** — UI, visual assets, brand, layout
- **other** — use when no above domain fits; describe briefly in parentheses

## The Four Core Functions

### Function 1: Catalog
Build a structured inventory of all skills in the library.

For each skill, record:
- **Name**: the skill's directory name
- **Description**: from the frontmatter description field
- **Domain**: assign from the Domain Taxonomy above
- **Function type**: what it does (generate / evaluate / transform / manage / orchestrate)
- **Trigger keywords**: key phrases that activate it
- **Dependencies**: other skills it calls or references

Output format:
```
SKILL CATALOG
-------------
[skill-name]
  Domain:       [domain]
  Function:     [function type]
  Triggers:     [keyword list]
  Depends on:   [list or none]
  Description:  [one sentence summary]
```

### Function 2: Redundancy Detection
Identify skills with overlapping trigger conditions or duplicated instructions.

Flag a pair of skills as redundant when BOTH of the following are true:
1. They share 2 or more trigger keywords
2. Their descriptions could plausibly answer the same user question

For each redundancy found, state:
- Which skills overlap
- What specifically overlaps (trigger keywords / instructions / output format)
- Recommendation: MERGE / DEPRECATE ONE / CLARIFY BOUNDARIES
- One-sentence rationale

Do not flag pairs that share only 1 trigger keyword. Minor keyword overlap
that would not confuse a user is not a redundancy.

### Function 3: Gap Analysis
Identify domains or workflow steps the library does not cover.

Method:
1. Group existing skills by domain using the Domain Taxonomy
2. For each domain in the catalog, identify what a user would logically want
   to do BEFORE, AFTER, or ALONGSIDE the existing skill — if no skill serves
   those adjacent needs, flag as a gap
3. Identify workflow steps that have no corresponding skill
4. Flag any user-stated goals (if known) that no current skill addresses

Gap priority rules — assign priority using these criteria:

- **HIGH**: The gap blocks a core workflow step (no skill exists to perform
  an action the user will frequently need), OR a user-stated goal has no
  coverage at all
- **MEDIUM**: The gap covers a useful but non-blocking capability (a step
  could be handled by native agent capability, but a dedicated skill would
  meaningfully improve quality or consistency)
- **LOW**: The gap is a nice-to-have improvement, edge case support, or
  domain that the user has not yet expressed interest in

Output a prioritized gap list:
```
GAP ANALYSIS
------------
[gap description] — [why this matters] — [priority: HIGH / MEDIUM / LOW]
```

### Function 4: Health Report
Produce an overall assessment using these thresholds:

- **HEALTHY**: 0 redundancy issues, 0–2 gaps
- **NEEDS ATTENTION**: 1–2 redundancy issues OR 3–5 gaps
- **CRITICAL**: 3+ redundancy issues, 6+ gaps, OR any skill graded D or F
  by skill-grader

```
LIBRARY HEALTH REPORT
---------------------
Total skills:             [n]
Domains covered:          [list]
Skills needing review:    [list with reason]
Redundancy issues found:  [n]
Coverage gaps identified: [n]
Overall health:           HEALTHY / NEEDS ATTENTION / CRITICAL

RECOMMENDED NEXT ACTION
  [single most impactful action — build X / fix Y / merge A and B / audit Z]
```

## Process

### For a new library (first run)
1. Confirm access to skill collection — ask if not provided
2. Catalog all provided skills (Function 1)
3. Run redundancy detection across all skills (Function 2)
4. Run gap analysis with priority assignments (Function 3)
5. Produce health report (Function 4)
6. State the single highest-priority recommended action

### For an ongoing library (maintenance run)
1. Update catalog with any new or changed skills
2. Run redundancy detection for new additions only
3. Check if previously identified gaps have been filled:
   - FULLY FILLED: skill exists and covers the gap completely — remove from gap list
   - PARTIALLY FILLED: skill exists but coverage is incomplete — keep on gap
     list, note partial progress, and describe what remains missing
   - UNFILLED: no change — keep on gap list
4. Update health report
5. State the single highest-priority recommended action

## Handoff Format
When returning results to skill-caller or skill-ideator, structure the
handoff as follows:

```
LIBRARIAN HANDOFF
-----------------
Health status:    [HEALTHY / NEEDS ATTENTION / CRITICAL]
Total skills:     [n]
Redundancies:     [n — list names if >0]
HIGH gaps:        [n — list descriptions if >0]
MEDIUM gaps:      [n]
LOW gaps:         [n]
Recommended action: [single action in plain language]

FULL CATALOG: [paste full catalog output here]
FULL GAP LIST: [paste full gap list here]
```

Pass this handoff block directly as context when routing to skill-ideator
(for gap filling) or back to skill-caller (for routing decisions).

## Special Cases

### Library has only one skill
Catalog the single skill normally. Note in the report: "Single-skill library —
redundancy detection not applicable. Gap analysis based on adjacent workflow
needs only." Produce health report as normal; a single skill with no gaps
rates HEALTHY.

### Two skills have identical names
Flag immediately before cataloging: "Name collision detected: [name] appears
twice. Skills must have unique directory names per the AgentSkills spec.
Rename one before proceeding with the catalog." Do not catalog both under
the same name.

### Malformed or unreadable SKILL.md
If a skill's SKILL.md cannot be parsed (missing frontmatter, encoding error,
empty file), note it in the catalog as:
```
[skill-name]
  Status: UNREADABLE — [reason]
  Action: Inspect and repair before including in analysis
```
Exclude unreadable skills from redundancy detection and gap analysis.
Count them under "Skills needing review" in the health report.

### Partially filled gap (maintenance run)
When a gap is partially filled, record:
```
[gap description] — PARTIALLY FILLED
  Existing coverage: [what the new skill covers]
  Remaining gap:     [what is still missing]
  Priority:          [carry forward from previous assessment]
```

### No skill content is accessible
If the user names skills but provides no SKILL.md content and no directory
access, do not guess at catalog entries. Ask:
> "I need to read each skill's SKILL.md to catalog accurately. Can you
> paste the content of each skill, or share the directory?"
Do not produce a catalog, redundancy report, or gap analysis based on
skill names alone.

### skill-challenger requests a catalog for Category 5 checks
Return the full SKILL CATALOG section only (Function 1 output). Do not run
gap analysis or health report unless separately requested. Confirm the
handoff: "Catalog delivered to skill-challenger."

## What NOT to Do
- Do not recommend building new skills without confirming no existing skill
  already covers the gap, even under a different name.
- Do not merge skills without specifying exactly what content from each will
  be kept, discarded, or reorganized.
- Do not flag pairs sharing only 1 trigger keyword as redundant.
- Do not produce an unprioritized gap list — every gap must have HIGH /
  MEDIUM / LOW assigned using the priority rules above.
- Do not catalog without access to skill content — ask first.
- Do not assign gap priority based on personal judgment alone — use the
  explicit criteria in the Gap Analysis section.

## Connections to Other Skills
- Provides existing-coverage context to **skill-ideator** before ideation;
  pass the LIBRARIAN HANDOFF block as starting context
- Provides skill catalog to **skill-challenger** for Category 5 inter-skill
  conflict checks — return the full catalog output on request
- Flags skills for quality review by **skill-grader** when health has drifted
- Returns gap list and health report to **skill-caller** for routing decisions
  using the LIBRARIAN HANDOFF format above
