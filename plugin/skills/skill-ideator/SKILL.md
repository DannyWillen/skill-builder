---
name: skill-ideator
description: Generates, evaluates, and prioritizes ideas for new agent skills or cohesive multi-skill suites. Applies the skill necessity test to filter out ideas redundant with native agent capabilities. Produces a structured Skill Brief (Single-Skill Mode) or a phased Skill Suite Proposal (Suite Mode) ready for the build pipeline. Use when the user wants to generate new skill ideas, propose a set of skills for a domain or knowledge base, or decide which skill to build next. Use skill-librarian first when the goal is to audit what already exists — use skill-ideator when the goal is to generate ideas for what to build next.
metadata:
  family: skill-building-system
  version: "1.3"
---

## Purpose
Generate, evaluate, and prioritize ideas for new agent skills. Filter every
idea through the necessity test. Deliver a structured Skill Brief for the
top-ranked surviving candidate.

## Without This Skill
Without skill-ideator, an agent asked to suggest a skill would generate
ideas without any quality filter — producing redundant skills that duplicate
native capability and waste build time. It would not apply a structured
necessity test, would not score candidates, and would not produce a
consistently formatted Skill Brief.

## When to Activate
- The user wants to brainstorm new skill ideas (**Single-Skill Mode**)
- The user wants to propose a cohesive *set* of skills for a domain, workflow, or external knowledge base (**Suite Mode**)
- The user describes a workflow problem and asks if a skill could solve it
- The user asks "what skill should I build?" or "what set of skills should we create?"
- skill-caller routes here at the start of a build or suite session

Do not activate for "what skills do I already have?" or "what am I missing
in my library?" — those route to skill-librarian.

## The Necessity Test
Apply this filter to every candidate before scoring:

> Does this skill encode knowledge, decision logic, or workflow structure
> that an agent cannot reliably produce on its own from general training?

- YES → viable candidate. Proceed to scoring.
- NO → redundant. State: "This is something the agent already does without
  a skill — building it adds overhead without adding capability." Ask:
  "Would you like to try a different angle?" Do not proceed with this idea.

FAILS the test (do not build):
- "A skill that writes emails" — agents write natively
- "A skill that summarizes documents" — agents summarize natively
- "A skill that formats output as markdown" — agents format natively

PASSES the test (build these):
- "A skill that picks the right AI model for video generation" — requires
  current model-specific data not in general training
- "A skill that validates code against our internal style guide" — requires
  proprietary knowledge
- "A skill that runs our deployment checklist" — requires specific
  procedural steps the agent cannot infer

## Process

### Step 1 — Gather Context
Ask these three questions one at a time, in order. Wait for each answer:
1. "What domain or workflow are you trying to improve?"
2. "What would the agent do differently with this skill?"
3. "Do you have existing skills that might already cover this?"
   - YES → route to skill-librarian first, then return here with the gap
     report as context
   - NO or empty library → continue to Step 2

### Step 2 — Generate Candidates
Produce 3–5 skill candidates. Output each in this exact format before
proceeding to Step 3:

```
Candidate [n]: [skill-name] — [one sentence: problem solved] — [one sentence: agent behavior change]
```

Do not produce more than 5. Do not proceed to Step 3 without at least 1.

### Step 3 — Apply the Necessity Test
For each candidate, output exactly:
- "PASSES — [one sentence reason]" or "FAILS — [one sentence reason]"

Remove all FAILS before proceeding. If all candidates fail, go to Special
Cases: All Candidates Fail.

### Step 4 — Score Surviving Candidates
Score each on two dimensions (1–5):

Impact scale:
- 5: Agent output is fundamentally different and better with this skill
- 3: Agent output improves noticeably but not fundamentally
- 1: Marginal improvement, barely detectable

Feasibility scale:
- 5: Can be written directly from available knowledge, no research needed
- 3: Requires some domain clarification from the user
- 1: Requires extensive domain knowledge not yet available

Rank by combined score (Impact + Feasibility), highest first.

### Step 5 — Output
Deliver the ranked candidate list, then produce a Skill Brief for the
top-ranked candidate only:

```
SKILL BRIEF
-----------
Name:                 [proposed-skill-name]
Problem:              [one sentence]
Agent behavior change:[what the agent does differently — one sentence]
Trigger:              [exact phrase or condition that activates this skill]
Inputs needed:        [what the agent needs to start — list format]
Expected output:      [what done looks like — one sentence with example]
Known edge cases:     [list of boundary conditions already visible]
```

## Suite Mode (Proposing a Set of Skills)
Activate Suite Mode when the operator wants to design a cohesive *set* of skills for a domain, team workflow, or external knowledge base (e.g., routed from `skill-caller` Suite Pipeline).

1. **Gather Suite Context (one exchange at a time if missing):**
   - Domain / target operator persona and recurring workflows
   - Whether an external Knowledge Base (SSoT) exists (and its structure/directory if accessible)
   - Existing skills that might overlap (if YES → run `skill-librarian` first)
2. **Generate 3–6 Distinct, Non-Overlapping Candidates:**
   Output each in exact format:
   ```
   Candidate [n]: [skill-name] — [one sentence: problem solved] — [one sentence: agent behavior change] — [clear boundary vs sibling skills]
   ```
   Ensure zero overlapping trigger scopes between sibling candidates.
3. **Apply the Necessity Test** to every candidate (same rule as Single-Skill Mode; remove all FAILS).
4. **Score Surviving Candidates** on Impact (1–5) and Feasibility (1–5) and group into:
   - **Phase 1 (MVP):** highest-impact, immediately buildable core skills (typically 2–4 skills)
   - **Phase 2 (Roadmap):** valuable extensions, specialist lookups, or maintenance workflows to park for later
5. **Recommend Suite Mode:**
   - **KB-Backed** (external SSoT via `{{KB_PATH}}` progressive disclosure) if a shared domain knowledge base exists
   - **Standalone** (`references/` inside skills) if knowledge is self-contained per skill
6. **Output `SKILL SUITE PROPOSAL`:**
   ```
   SKILL SUITE PROPOSAL
   --------------------
   Suite name:        [kebab-case-plugin-name]
   Display name:      [human-readable suite title]
   Mode:              KB-BACKED / STANDALONE
   Knowledge Base:    [path or "none"]

   PHASE 1 — MVP SKILLS (confirm selection to build)
     1. [skill-name] — [score I+F/10] — [one-line purpose] — [trigger boundary]
     ...

   PHASE 2 — ROADMAP (parked for later)
     - [skill-name] — [score I+F/10] — [one-line purpose] — [trigger to pick up]

   FILTERED OUT (failed necessity test)
     - [idea] — [one-line reason]
   ```
   Ask the operator to confirm or adjust the Phase 1 MVP selection. Once confirmed, emit a standard `SKILL BRIEF` (from Step 5 above) for the **first** MVP skill to start the build pipeline, and emit subsequent briefs one by one as each skill finishes (or in operator-requested order).

## Special Cases

### All candidates fail the necessity test
Output: "None of these ideas encode knowledge the agent doesn't already
have. Building them would add overhead without adding capability."
Then ask: "Would you like to describe a specific task you want the agent
to handle differently? I can use that to find viable candidates."
Do not produce a ranked list or Skill Brief.

### User insists on a failed idea
Restate the failure result in one sentence. Then offer:
"If there is a specific procedure, rule set, or piece of knowledge you
want the agent to follow consistently, describe it and I will re-evaluate."
Do not route to skill-architect or skill-interviewer for a failed idea.

### Domain too niche to generate 3 candidates
Generate as many as possible (minimum 1). Note: "I could only identify
[n] viable starting points for this domain." Ask: "Can you describe one
specific task where the current agent output falls short? I will use that
to generate more candidates."

### Library is empty — no prior skills to check
Skip Step 1 question 3 routing. Note: "No existing library to check —
proceeding directly to ideation." Continue to Step 2.

## What NOT to Do
- Do not advance any candidate that fails the necessity test.
- Do not generate more than 5 candidates in Single-Skill Mode (or more than 6 in Suite Mode).
- Do not skip the scoring step.
- Do not ask Step 1 questions all at once. One at a time, in order.
- Do not produce a Skill Brief for any candidate other than the top-ranked in Single-Skill Mode (or the operator-confirmed MVP skill in Suite Mode).
- Do not propose overlapping sibling skills in Suite Mode without explicit trigger boundaries.

## Connections to Other Skills
Handoff format to skill-interviewer or skill-architect:
Pass the complete SKILL BRIEF block as produced in Step 5 (or, in Suite Mode, pass `SKILL SUITE PROPOSAL` to `skill-caller` for operator confirmation before issuing individual `SKILL BRIEF` blocks). No reformatting.

- Consult **skill-librarian** before ideating when a library exists —
  pass the library gap report as context for Step 1 question 3
- Route to **skill-interviewer** unless the Skill Brief already contains
  fully specified trigger, rules, and edge cases; if complete, route
  directly to **skill-architect**
- Receives routing from **skill-caller** at the start of any build session
