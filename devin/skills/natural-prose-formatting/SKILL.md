---
name: natural-prose-formatting
description: Strip LLM-style formatting tells from prose. Use when writing or reviewing articles, essays, posts, or papers. Bans em/en dashes, antithesis patterns, bold abuse, list abuse, and hedging filler. Language-agnostic; applies to English, Tamil, and other prose.
---

# Natural Prose Formatting

Remove the formatting habits that make text read as machine-generated. Apply to any writing or review task (English, Tamil, or other prose).

## 1. No em dash or en dash

- **Banned:** `—` (em dash, U+2014) and `–` (en dash, U+2013).
- **Replace with:** comma, period, colon, parentheses, or sentence break (whichever fits the meaning).
- **Why:** em dash is the most distinctive LLM tell. A natural human draft uses it once a page at most; machine drafts use it once a paragraph.

| Pattern | Replace with |
|---|---|
| `X — clarification — Y` | `X, clarification, Y` or `X (clarification) Y` |
| `X — Y` (afterthought) | `X. Y.` (two sentences) |
| `1990–2010` (year range) | `1990 to 2010` or `1990-2010` (hyphen) |
| `chapter 3–5` | `chapters 3 to 5` |

Plain hyphen `-` is fine. Only em (`—`) and en (`–`) dashes are banned.

## 2. No antithesis / "not just X but Y"

Ban these rhetorical scaffolds. They are LLM tells, not natural prose:

- "It's not just X, it's Y."
- "More than just X, it is Y."
- "Not only X but also Y."
- "X isn't about Y, it's about Z."
- "This is X. But it is also Y."

Say what the thing IS directly. Don't introduce it by what it isn't.

## 3. No bold or italic mid-paragraph

- **Bold** is reserved for section headings and table headers.
- *Italic* is reserved for book titles, foreign-language words on first use, and quoted phrases.
- Do not bold or italicize random keywords for "emphasis". If a word matters, the sentence should make it matter.

## 4. No list abuse in prose

In essays, articles, and narrative writing, prefer flowing paragraphs. Use a bulleted or numbered list only when **all three** hold:

1. There are 3+ genuinely parallel items.
2. Order or scannability matters more than rhythm.
3. The items don't naturally connect with conjunctions.

Convert to prose: two-item lists, lists where each bullet is a full multi-sentence paragraph, and lists used to break up a single argument.

## 5. No hedging filler

Banned openers and connectives:

- "It's worth noting that…"
- "It is important to note…"
- "In essence…" / "At its core…"
- "Ultimately…" / "In conclusion…"
- "Furthermore…" / "Moreover…" (when not adding genuine new content)

Just make the point.

## 6. No sentence-internal "—" for asides

If you need an aside, choose: comma (light), parentheses (parenthetical), or a separate sentence (strong). The em dash aside is the single most common machine pattern; eliminate it.

## 7. No horizontal rules (`---`) in markdown

Do not use `---`, `***`, or `___` as section dividers in markdown documents. Use headings (`##`, `###`) to separate sections. Horizontal rules are a visual crutch that substitutes for proper document structure. The only exception is YAML frontmatter delimiters and Marp slide separators, where `---` has a functional meaning.

## Output expectation

When applying this skill during review, list each violation by category and quote the offending text. When applying during writing, draft the prose without the banned patterns from the start (do not write LLM-style and self-correct).
