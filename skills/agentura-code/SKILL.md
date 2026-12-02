---
name: agentura-code
description: Use when navigating, reviewing or refactoring a codebase in any high-level language. Covers Serena symbol tools, ast-grep structural search, Semgrep and the compiler/test feedback loop.
---

# Code intelligence

## Navigation

- Start with Serena (`agentura-serena`) symbol tools: find a symbol, find its references, then read only the relevant declaration and call sites. Do not dump whole files into context.
- Use `--project-from-cwd` semantics: activate the repository root, not a subdirectory.

## Structural edits

- Use `ast-grep` for structural search and rewriting: `ast-grep run --pattern '...' --lang <lang>`. Do not approximate syntax with regex.
- Preview every rewrite (`ast-grep run` without `--update-all`) and inspect the diff before applying.
- Keep edits consistent with the surrounding style, naming and error-handling patterns.

## Verification

- Close the loop with the project's own tools: `ruff`/`pyright`, `tsc`/`eslint`, `cargo clippy`, `go vet`, `clang-tidy`, then the test suite.
- For security-sensitive changes, run Semgrep (`agentura-semgrep mcp` or `agentura-semgrep scan`) and address high-confidence findings before finishing.
- Do not add dependencies, abstractions or configuration that the task does not require.
