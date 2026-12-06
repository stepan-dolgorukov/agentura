---
name: agentura-prose
description: Use when drafting or editing academic and technical prose in Russian or English. Covers Vale style checks, Typst/LaTeX compilation, structure, and removal of LLM clichés.
---

# Prose quality

## Checks before calling the text done

- Run `vale` on Markdown or TeX files and fix style, readability and terminology warnings. For TeX, Vale already skips formulas, citations and verbatim blocks.
- Compile the document after structural edits: `typst compile file.typ` or `latexmk -pdf file.tex`. Fix the reported errors instead of guessing.
- Run `agentura-markitdown` when a PDF or DOCX must be inspected as Markdown.

## Structure

- One claim per paragraph; put the topic sentence first.
- Methods and data belong in the methods section, not in the introduction.
- Replace nominalizations and chains of genitives with verbs.
- Keep terminology consistent: one term per concept, including across Russian and English abstracts.

## Style

- Remove LLM clichés: "it is important to note", "in today's world", "delve", "в современном мире", "стоит отметить", "играет важную роль".
- Prefer concrete numbers, units and conditions over qualitative claims.
- Avoid first-person plural unless the venue explicitly allows it; in Russian academic style prefer impersonal constructions.
- Do not change numbers, formulas, citations or quoted text while editing style.

## Delivery

- For DOCX/PDF deliverables use the bundled `docx`, `pdf` and `doc-coauthoring` skills.
- Preserve tracked changes and comments when editing an existing Word file.
