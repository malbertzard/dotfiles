---
name: locus
description: >-
  Navigate code via the Locus MCP server (LSP-backed explore, symbols, hover,
  definitions, references, diagnostics) before reading full files. Auto-apply on
  programming tasks when Locus MCP tools (locus_*) are available or the workspace
  has a supported language server (rust-analyzer, gopls, clangd, pyright,
  typescript-language-server). Use when exploring unfamiliar code, finding
  types/functions, tracing callers/callees, or inspecting symbols without dumping
  whole files.
---

# Locus — navigate before reading

Locus is an MCP server that wraps LSP. Prefer `locus_*` tools over bulk file reads
or broad greps when exploring structure or locating symbols.

## When to apply

Apply whenever **any** of these is true:

- MCP tools named `locus_*` are available in this session
- The task is code navigation / understanding in a language Locus supports
  (Rust, Go, C/C++, Python, TypeScript/JavaScript) and a matching language
  server is expected on `PATH`

If Locus MCP is missing, do not invent `locus_*` calls. Fall back to normal tools
and, if the user wants Locus, follow [setup.md](setup.md).

## Default workflow

```
explore / workspace_symbols → hover / definition / inspect → selective read
```

1. **Discover** — `locus_explore` on a file or directory; or
   `locus_workspace_symbols` when the file is unknown.
2. **Zoom** — `locus_inspect` (one-shot) or `locus_hover` /
   `locus_definition` / `locus_type_definition` at a position.
3. **Trace** — `locus_references`, `locus_implementation`, or
   `locus_call_hierarchy` for impact / call graph.
4. **Read** — only the tight line range Locus identified (host Read/open),
   not the whole file.
5. **After edits** — `locus_diagnostics` on the touched file (or workspace).

## Rules

- Paths are **workspace-relative**. Positions are **1-based** (line and column).
- Do not read entire source files until semantic navigation named the range.
- Prefer `locus_inspect` over chaining hover + definition when you want one symbol.
- Prefer `locus_explore` over `locus_document_symbols` for a first outline.
- Logs/debug for Locus itself belong on stderr; never treat MCP stdout as logs.

## Tool chooser

| Goal | Tool |
| --- | --- |
| Outline a file or dir | `locus_explore` |
| Find symbol by name | `locus_workspace_symbols` |
| Hierarchy in one file | `locus_document_symbols` |
| Type + docs at position | `locus_hover` |
| Jump to definition | `locus_definition` |
| Type of a value | `locus_type_definition` |
| Usages | `locus_references` |
| Trait/interface impls | `locus_implementation` |
| Callers / callees | `locus_call_hierarchy` |
| Errors / warnings | `locus_diagnostics` |
| Hover + def + short excerpt | `locus_inspect` |

Details and argument shapes: [tools.md](tools.md).  
Install / Cursor MCP / env: [setup.md](setup.md).

## Anti-patterns

- Dumping a whole file to "look around" when `locus_explore` would suffice
- 0-based line/column arguments
- Absolute paths when a workspace-relative path works
- Calling Locus for non-code assets or languages with no server on `PATH`
