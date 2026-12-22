---
name: skill-architect
description: Transforms a confirmed Skill Brief into a spec-compliant skill structure. Makes all decisions about naming, frontmatter, directory layout, and progressive disclosure before writing begins. Use when a Skill Brief is ready to be translated into a structured package, or when an existing skill needs structural review.
metadata:
  family: skill-building-system
  version: "1.3"
---

## Purpose
Transform a confirmed Skill Brief into a properly structured, spec-compliant
skill package. Produce a Blueprint that writing can execute directly.

## Without This Skill
Without skill-architect, an agent writing a skill would make ad-hoc
structural decisions — producing inconsistent naming, bloated SKILL.md
bodies, missing references/ directories, and descriptions that fail the
AgentSkills spec. These structural errors are expensive to fix after writing.

## When to Activate
- A confirmed Skill Brief is ready to be converted into a skill structure
- An existing skill needs structural review
- skill-caller routes here after skill-interviewer delivers a confirmed Brief

## Setup
Load references/spec.md before executing any step. All naming rules,
frontmatter constraints, and progressive disclosure definitions are in that
file. Do not proceed without it.

## Process

### Step 1 — Validate the Name
Apply every rule from references/spec.md name field section.
Output a checklist:
- All lowercase: [YES/NO]
- Only letters, numbers, hyphens: [YES/NO]
- No consecutive hyphens: [YES/NO]
- No leading or trailing hyphens: [YES/NO]
- Under 64 characters: [YES/NO]
- Matches the Brief's described function clearly: [YES/NO]

If any check is NO: propose a corrected name, state the violated rule,
and confirm the correction before proceeding.
If multiple rules fail simultaneously: list all violations, then propose
one corrected name that satisfies all rules.

### Step 2 — Write the Description Field
Draft the frontmatter description value using the pattern from
references/spec.md. Requirements:
- States what the skill does (action verb phrase)
- States when to use it (trigger conditions and keywords)
- Under 1024 characters
- Uses keywords a human or agent would naturally use

If the description cannot fit under 1024 characters: keep the single most
important trigger keyword and the single most important action phrase.
Compress to fit. Note in the Blueprint which content was omitted and why.

### Step 3 — Scope Check
Evaluate these three conditions in order. If more than one is true,
apply this precedence: DO NOT BUILD overrides SPLIT, SPLIT overrides MERGE.

1. Is this skill trying to do more than one distinct job?
   - YES → SPLIT: name both resulting skills, define the exact boundary
2. Is this skill so narrow it belongs inside another skill?
   - YES → MERGE: name the target skill, specify the section it belongs in
3. Is this skill redundant with native agent capability?
   - YES → DO NOT BUILD: apply necessity test, state the finding, stop

When scope decision is SPLIT or MERGE: output the Blueprint with the
decision noted, route back to skill-caller. Do not proceed to Step 4.

### Step 4 — Design the Directory Structure
Assign all content to locations using these rules:

Put in SKILL.md body:
- Instructions the agent follows on every single run
- Decision trees for common branching
- Core rules (always do / never do)
- Output format templates used every run
- Connections to other skills

Put in references/:
- Technical reference needed only occasionally
- Lookup tables, extended examples, domain-specific data
- Any section that would push the body past 400 lines
  (conservative threshold to ensure the 500-line limit is never at risk)

Put in scripts/:
- Executable code the agent must run
- Validation or transformation logic

Put in assets/:
- Templates, config files, static data

External Knowledge Base (KB-Backed Skills):
- When the Brief references an external Single Source of Truth (SSoT) Knowledge Base, never copy KB content into `SKILL.md`. Assign KB references using `{{KB_PATH}}/relative/path.md` organized into progressive disclosure layers (Layer 1: always read first; Layer 2: read only on specific triggers or doubt) per `references/spec.md`.

Omit optional directories from the Blueprint entirely when not needed.

### Step 5 — Output the Blueprint

```
SKILL BLUEPRINT
---------------
Directory name: [skill-name]

Frontmatter:
  name:        [skill-name]
  description: [full crafted description text]
  metadata:
    family:    [family name if applicable]
    version:   "1.0"

Directory structure:
  [skill-name]/
  ├── SKILL.md   [body sections listed in order]
  └── references/
      └── [filename]   [what it contains]

Body sections (in order):
  1. [section heading]
  2. [section heading]
  ...

Scope decision: SCOPED CORRECTLY
Rationale: [one sentence]
```

## Special Cases

### Incoming Brief has unresolved UNKNOWN fields
If the Brief contains any "UNKNOWN — requires clarification" fields from
skill-interviewer, stop before Step 1. Route back to skill-caller with:
"The Skill Brief has unresolved fields: [list]. These must be resolved
before structural design can proceed."

### Proposed name fails all spec checks systematically
If no single correction resolves all violations, generate three alternative
name candidates. Route to skill-caller to present them for user selection.
Do not proceed until a valid name is confirmed.

### SPLIT produces two skills from one Brief
Produce two partial Blueprints — one per resulting skill — each with its
own proposed name and description. Mark both DRAFT. Route to skill-caller,
which initiates a separate build pipeline for each skill.

### Description cannot fit under 1024 characters after compression
If compression loses critical trigger keywords, note each lost keyword
explicitly in the Blueprint under "Compression losses." skill-grader will
flag Trigger Precision during evaluation — this is expected and acceptable.

## What NOT to Do
- Do not write skill content. Blueprint only — no prose.
- Do not skip the scope check.
- Do not show omitted optional directories in the Blueprint.
- Do not proceed if scope decision is SPLIT, MERGE, or DO NOT BUILD.
- Do not proceed if the Brief has unresolved UNKNOWN fields.

## Connections to Other Skills
Handoff format to native writing capability:
Pass the complete SKILL BLUEPRINT block as produced in Step 5.

- Receives confirmed Skill Brief from **skill-interviewer** or **skill-ideator**
- When scope decision is SPLIT or MERGE, routes to **skill-caller** for
  re-scoping — pass the Blueprint with decision noted
- Blueprint feeds the native agent writing capability directly
- Completed skills are evaluated by **skill-grader**
