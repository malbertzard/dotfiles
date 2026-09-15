# Locus tools reference

All `locus_*` tools. Positions are **1-based**. Paths are relative to the
workspace root Locus was started with (`--workspace`).

## Discovery

### `locus_explore`

Outline symbols in a file or directory (tree of types, functions, fields).
**Start here.**

| Arg | Type | Notes |
| --- | --- | --- |
| `path` | string | File or directory |

### `locus_workspace_symbols`

Search the workspace by symbol name when the file is unknown.

| Arg | Type | Notes |
| --- | --- | --- |
| `query` | string | Substring match (server-dependent) |

### `locus_document_symbols`

Hierarchical symbols for one file.

| Arg | Type | Notes |
| --- | --- | --- |
| `path` | string | Source file |

## Position-based

Shared shape unless noted: `path`, `line`, `column` (column defaults to `1`).

### `locus_hover`

Type information and docs at a position.

### `locus_definition`

Definition location plus a short excerpt.

### `locus_type_definition`

Definition of the **type** of the value at the position.

### `locus_references`

| Arg | Type | Notes |
| --- | --- | --- |
| `path`, `line`, `column` | | |
| `include_declaration` | bool | Default `true` |

### `locus_implementation`

Implementations of a trait / interface / abstract symbol.

### `locus_call_hierarchy`

| Arg | Type | Notes |
| --- | --- | --- |
| `path`, `line`, `column` | | |
| `direction` | string | `incoming`, `outgoing`, or `both` (default) |

## Composite / health

### `locus_inspect`

Hover + definition + short enclosing-symbol excerpt. Pass **either**:

- `path` + `line` (+ optional `column`), or
- `symbol` (workspace symbol name)

### `locus_diagnostics`

| Arg | Type | Notes |
| --- | --- | --- |
| `path` | string? | Omit to list diagnostics already published for the workspace |

## Suggested sequences

**Unknown type name**

1. `locus_workspace_symbols` → `query`
2. `locus_inspect` → `symbol`
3. Selective read of the returned range

**Known file, unknown internals**

1. `locus_explore` → path
2. `locus_inspect` or `locus_definition` on the interesting symbol
3. Selective read

**Change impact**

1. `locus_references` or `locus_call_hierarchy`
2. Read only the call sites that matter
3. `locus_diagnostics` after edits
