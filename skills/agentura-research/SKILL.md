---
name: agentura-research
description: Use when writing or reviewing scientific papers, literature reviews, grants, or any citation-heavy text. Covers the Zotero, arXiv and OpenAlex MCP servers, citation verification, bibliography hygiene and Russian-source caveats.
---

# Research workflow

## Sources

- Search the user's Zotero library first (`agentura-zotero` tools). Prefer papers the user already collected over new web results.
- Use `agentura-arxiv` to find preprints, read original LaTeX sections, and export BibTeX.
- Treat web search as discovery only. A claim from a blog or news site is not a scientific source.

## Citation verification

1. Every reference must resolve to a real record with a DOI, arXiv ID, ISBN, or a stable URL.
2. Verify each DOI/arXiv ID through `agentura-openalex` or Crossref before adding it to the bibliography. Check title, first author, year and venue, not just the identifier.
3. If a record cannot be confirmed, drop it or mark it explicitly as unverified. Never invent a plausible-looking citation, page range, or DOI.
4. Prefer the published version; note the preprint version when only that exists.
5. Keep a one-line note for each source explaining what it supports.

## Russian sources

- eLibrary / РИНЦ and most ВАК journals are poorly indexed by OpenAlex and Crossref. Verify them manually on eLibrary and say that the check was manual.
- Use Zotero CSL styles for ГОСТ (for example ГОСТ Р 7.0.5-2008) and re-check numbering after every insertion.
- Do not transliterate Russian titles unless the citation style requires it.

## Writing

- Separate fact, interpretation and hypothesis in the text.
- State the research question, method, data and limitations explicitly; avoid unsupported generalizations.
- When summarizing a paper, attribute the claim to its authors and year, not to "research shows".
- After editing, re-run the bibliography check: no orphan entries, no missing DOIs, no duplicated keys.
