# Skill Grading Rubric — Full Anchor Descriptions
Load this file in Step 2 of skill-grader before scoring any dimension.
Use intermediate scores (2 or 4) when the skill falls between anchors.

## Dimension 1: Necessity
5: Encodes clearly specialized knowledge (proprietary procedures, current
   external data, domain-specific rubrics, platform routing) with no
   reasonable agent-native alternative.
3: Mixed — some specialized content alongside sections the agent would
   produce anyway from general training.
1: Entirely redundant with native agent capability. Should not exist.

## Dimension 2: Trigger Precision
5: Trigger conditions are specific, keyword-rich, and unambiguous.
   Clearly distinguishes from adjacent skills handling similar requests.
3: Trigger conditions present but could match unintended scenarios, or
   do not clearly distinguish from at least one other skill in the library.
1: Trigger conditions are vague, missing, or so broad anything matches.

## Dimension 3: Instruction Clarity
5: Every step tells the agent exactly what to do. No step requires
   guessing, inferring intent, or filling unstated logic. Output formats
   are specified precisely with templates or examples.
3: Most steps clear, but at least one requires interpretation, contains
   ambiguous language, or leaves the agent to decide something the skill
   should have decided.
1: Instructions vague, contradictory, or so incomplete that different
   agents produce meaningfully different outputs from the same input.

## Dimension 4: Scope
5: Single, well-defined responsibility. Nothing meaningful to add or
   remove without changing the core function.
3: Mostly focused but contains at least one section belonging in a
   different skill, or handles a second distinct job that could be split.
1: Attempting two or more clearly distinct jobs. Should be split.

## Dimension 5: Progressive Disclosure
5: SKILL.md body contains only core instructions (under 500 lines).
   Extended reference material in references/. Executable logic in
   scripts/. Nothing bloated.
3: Mostly organized but at least one significant section in the body
   would be better in references/ (infrequently needed or too large).
1: Everything in SKILL.md body regardless of size or frequency of use.
   No use of references/ or scripts/ even where clearly appropriate.

## Dimension 6: Composability
5: Clean, explicit boundaries. States what it receives and what it hands
   off. No duplication of what other skills do. No conflicts.
3: Mostly clean but minor overlap with another skill detectable, or
   connections to related skills implied but not stated.
1: Significant duplication. Active conflicts with other skills.
   No acknowledgment of related skills.

## Dimension 7: Edge Case Coverage
5: Common edge cases explicitly named with specific handling instructions.
   Tells the agent what to do when inputs are malformed, incomplete,
   ambiguous, or outside intended scope.
3: Some edge cases acknowledged (e.g. What NOT to Do section exists) but
   at least two realistic failure scenarios have no handling instructions.
1: No edge cases addressed. Happy path only. Breaks on non-ideal inputs.

## Dimension 8: Agent-Readability
5: Imperative mood throughout. Numbered sequences. Explicit IF/THEN
   decision points. Output formats defined with templates or examples.
   No decorative prose. No subjective qualifiers.
3: Mostly agent-readable but at least one passage of narrative prose
   that introduces inconsistency between different agent runs.
1: Written for human readers. Passive voice, narrative structure.
   Different agents follow it differently.

## Grade Mapping
4.50–5.00 = A
3.50–4.49 = B
2.50–3.49 = C
1.50–2.49 = D
Below 1.50 = F
