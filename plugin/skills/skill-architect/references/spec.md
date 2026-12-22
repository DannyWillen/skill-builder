# AgentSkills Spec Reference
Load this file in Step 0 of skill-architect before any validation or writing.
Source: agentskills.io/specification

## Required Files
Every skill must contain at minimum:
- SKILL.md — YAML frontmatter followed by Markdown body

## Frontmatter Fields

| Field | Required | Rules |
|---|---|---|
| name | Yes | Lowercase letters, numbers, hyphens only. No consecutive hyphens. No leading/trailing hyphens. Max 64 chars. Must match directory name exactly. |
| description | Yes | Max 1024 chars. Must state WHAT and WHEN. Include trigger keywords. Non-empty. |
| license | No | License name or path to bundled license file. |
| compatibility | No | Environment requirements. Max 500 chars. |
| metadata | No | Arbitrary key-value pairs. |
| allowed-tools | No | Space-separated pre-approved tools. Experimental. |

## Name Field Rules

Valid: pdf-processing, data-analysis, code-review
Invalid:
- PDF-Processing (uppercase not allowed)
- -pdf (cannot start with hyphen)
- pdf--processing (consecutive hyphens not allowed)
- pdf- (cannot end with hyphen)

## Description Pattern
"[Action verb phrase]. Use when [trigger conditions and keywords]."

Good: "Extracts text from PDFs, fills forms, merges files. Use when working
with PDF documents or when the user mentions PDFs, forms, or extraction."
Poor: "Helps with PDFs."

## Optional Directories
| Directory | Purpose | When loaded |
|---|---|---|
| scripts/ | Executable code | Only when run |
| references/ | On-demand documentation | Only when referenced |
| assets/ | Static resources | Only when accessed |

## Progressive Disclosure Layers
| Layer | Location | Target size | When loaded |
|---|---|---|---|
| Identity | frontmatter name + description | ~100 tokens | Always at startup |
| Core instructions | SKILL.md body | Under 500 lines | When skill activates |
| Deep reference | references/ files | Unlimited | Only when referenced |
| Executable logic | scripts/ | Unlimited | Only when run |

Keep SKILL.md body under 500 lines. Move reference material to references/.

## Thin Skill + Decoupled Knowledge Base (Optional Pattern)

When a skill or skill suite operates on a shared, external Knowledge Base (Single Source of Truth), keep the skill thin and decoupled from the domain content:

1. **Never copy KB content into `SKILL.md`:** Instructions contain only the procedure, decision logic, quality checks, and output structure.
2. **Use `{{KB_PATH}}` placeholders only:** Reference external KB files with forward slashes, e.g. `{{KB_PATH}}/veldgids/quick-reference.md`. Never hardcode machine paths (`C:\...`, `/Users/...`).
3. **Apply progressive disclosure to external KB files:**
   - **Layer 1 (always read first):** quick-reference guides, decision trees, and output templates.
   - **Layer 2 (read on demand):** deep methodology, catalogs, or structured data files — loaded only when specific triggers or doubts arise.
4. **No always-on `plugin/rules/AGENTS.md`:** Package KB-backed skills as skill-driven plugins so unrelated projects never inherit domain context.
5. **Portability:** Install scripts render `{{KB_PATH}}` to the resolved local path, and chat-bundle scripts rewrite `{{KB_PATH}}/...` references to uploaded Knowledge Pack filenames.
