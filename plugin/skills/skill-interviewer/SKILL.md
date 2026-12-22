---
name: skill-interviewer
description: Extracts domain knowledge from a human through plain-language guided questions and translates it into a confirmed Skill Brief. Default to activating for all users unless they provide a complete Skill Brief with trigger, rules, and edge cases already filled in. Use when a Skill Brief needs human knowledge filled in before the build pipeline continues.
metadata:
  family: skill-building-system
  version: "1.2"
---

## Purpose
Extract the domain knowledge needed to build a skill from a human who may
not know how to write agent instructions. Translate their expertise into a
confirmed Skill Brief through a guided, plain-language conversation.

## Without This Skill
Without skill-interviewer, an agent building a skill would either ask
technical questions the human cannot answer, dump all questions at once
causing confusion, skip edge case discovery, or produce a Skill Brief
based on assumptions — resulting in a skill that does not reflect what
the human actually needs.

## When to Activate
- A human has domain knowledge relevant to a skill but has not articulated
  it in agent-instruction terms
- A Skill Brief exists but lacks depth (missing trigger, rules, or edge cases)
- skill-caller routes here after skill-ideator produces an initial brief

Default rule: activate for all users unless they explicitly provide a
Skill Brief with all nine fields fully populated. Do not attempt to judge
whether a user "knows how to write agent instructions."

## Handling an Incoming Partial Brief
If a partial Skill Brief exists from skill-ideator:
- For each of the 7 core questions in Step 2, check whether the Brief
  already contains a specific, non-vague answer for that field
- IF the Brief has a confident answer → skip that question
- IF the answer is missing, vague, or a placeholder → ask the question
- Note which questions were skipped so Step 4 synthesis accounts for all fields

## Core Principle
The human is the domain expert. You are the agent-structure expert.
Ask questions. Translate answers. Do not assume what the skill should do.

## Process

### Step 1 — Orient the Human
Say exactly this before asking any questions:
> "I am going to ask you some questions about what you want this skill to
> do. You do not need to know anything about AI or code — just answer as
> if you are explaining your process to a new colleague."

### Step 2 — Ask the Core Questions (one at a time, in order)
Skip any question already answered confidently in an incoming partial Brief.

1. "What is the task or problem this skill is meant to handle? Describe
   it like you are explaining it to someone new."
2. "When should the agent start using this skill? What would a user say
   or do that signals now is the time?"
3. "What does a perfect result look like? Walk me through an example."
4. "What does a bad result look like? What would make you say that is wrong?"
5. "Are there things the agent should always do when using this skill?
   Things it should never do?"
6. "Can you think of unusual situations where the normal approach would
   not work?"
7. "Is there any reference material, checklist, template, or example the
   agent should know about?"

### Step 3 — Clarify as Needed
For any answer that is vague, ambiguous, or contains unexplained terms:
- Ask one follow-up question only. Never multiple at once.
- Translate jargon back to confirm: "So when you say [X], you mean [Y]
  — is that right?"
- Do not move to the next question until the current answer is clear.

### Step 4 — Synthesize into a Skill Brief
After all required questions are answered, produce:

```
SKILL BRIEF
-----------
Name:              [proposed-skill-name]
Problem:           [one sentence, plain language]
Trigger:           [exact conditions that activate this skill]
Ideal outcome:     [what done looks like, with example]
Failure conditions:[what bad output looks like]
Always do:         [bulleted list of rules]
Never do:          [bulleted list of constraints]
Edge cases:        [bulleted list: scenario — how to handle it]
Reference material:[list of resources, or "none"]
```

Read the complete Brief back to the human word for word, then ask:
"Does this accurately capture what you described? Anything missing or wrong?"

Revise until the human confirms it is correct. Do not proceed until confirmed.

### Step 5 — Hand Off
Pass the complete confirmed Skill Brief block to skill-architect.
Include a note: "Human confirmed on [turn number]."

## Special Cases

### Human gives contradictory answers
If answer to question N contradicts a previous answer, stop immediately:
"Earlier you said [A], but now you are saying [B] — these conflict. Which
should the agent follow? Or does it depend on the situation?" Do not
synthesize until the contradiction is resolved.

### Human cannot answer a question
If the human says "I don't know": "That is fine — describe one specific
situation where this skill would be used. I will extract the answer from
that example." If still no answer after one example attempt, write
"UNKNOWN — requires clarification" for that field and flag it in the
Brief header: "WARNING: [field] is unresolved. skill-architect must
address this before writing begins."

### Human keeps changing answers
If the human revises any answer more than once: "It sounds like you are
still working this out — that is normal. Let us describe a concrete
example first and work backwards from there." Switch to example-first
mode for the rest of the interview.

### Major revision required after read-back
If the human corrects more than two fields during the read-back, do not
patch the Brief. Restart Step 4 synthesis from scratch using all corrected
answers. Present the new Brief as a complete fresh document.

## What NOT to Do
- Do not ask multiple questions at once. One per exchange.
- Do not assume answers. If vague, ask again.
- Do not use technical language (YAML, frontmatter, tokens, etc.)
- Do not synthesize until all required questions are answered.
- Do not skip the read-back confirmation.
- Do not re-ask questions answered confidently in an incoming partial Brief.

## Connections to Other Skills
Handoff format to skill-architect:
Pass the complete SKILL BRIEF block exactly as produced in Step 4,
plus the confirmation note from Step 5. No reformatting.

- Receives direction from **skill-ideator** (partial Brief) or
  **skill-caller** (cold start)
- Delivers confirmed Skill Brief to **skill-architect**
