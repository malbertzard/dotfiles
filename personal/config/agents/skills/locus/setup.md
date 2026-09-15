# Locus setup

Source project: `~/code/proj/Locus` (MCP stdio server; LSP client, not an LSP
server itself).

## Requirements

| Need | Detail |
| --- | --- |
| Rust | Stable **1.88+** (`edition = "2024"`) |
| Binary | `cargo install --path ~/code/proj/Locus` or Nix package `locus` / `withServers` |
| Language servers on `PATH` | Only those for languages you care about |
| MCP host | Cursor / Claude Desktop / other stdio MCP client |

### Default language servers

| Language | Command | Extensions |
| --- | --- | --- |
| Rust | `rust-analyzer` | `.rs` |
| Go | `gopls` | `.go` |
| C/C++ | `clangd` | `.c`, `.h`, `.cpp`, … |
| Python | `pyright-langserver --stdio` | `.py`, `.pyi` |
| TS/JS | `typescript-language-server --stdio` | `.ts`, `.tsx`, `.js`, `.jsx` |

Optional override: copy Locus `examples/config.toml` to `.locus.toml` at the
workspace root (or pass `--config`).

Workspace root is discovered by walking up for `.git`, `Cargo.toml`, `go.mod`,
`package.json`, `pyproject.toml`, `compile_commands.json`, `CMakeLists.txt`.

## Install binary

```bash
cargo install --path ~/code/proj/Locus
# Rust LS:
rustup component add rust-analyzer
```

Nix (from the Locus flake): `packages.locus` or `packages.withServers` (wraps
PATH with pinned servers).

## Run

```bash
locus --workspace /absolute/path/to/project
```

Stdio = MCP only. Logs go to **stderr**.

Smoke test (needs `mcp` Python package + `rust-analyzer` for the Rust fixture):

```bash
python3 ~/code/proj/Locus/examples/agent_smoke_test.py \
  --workspace ~/code/proj/Locus/tests/fixtures/rust
```

## Cursor / Claude MCP config

Merge into MCP settings (absolute `--workspace`; adjust homes for this machine):

```json
{
  "mcpServers": {
    "locus": {
      "command": "locus",
      "args": ["--workspace", "/absolute/path/to/project"],
      "env": {
        "CARGO_HOME": "/usr/local/cargo",
        "RUSTUP_HOME": "/usr/local/rustup"
      }
    }
  }
}
```

On this NixOS/Home Manager host, set `CARGO_HOME` / `RUSTUP_HOME` to whatever
`echo $CARGO_HOME $RUSTUP_HOME` shows in a working rustup shell (MCP hosts often
sanitize the environment; rust-analyzer needs those homes).

Reference copies live in the Locus repo: `examples/cursor-mcp.json`.

## Agent checklist when Locus fails

1. Is `locus` on `PATH` for the MCP host process?
2. Is `--workspace` an absolute path to the project being edited?
3. Is the language server for that file on `PATH` inside the MCP env?
4. For Rust: are `CARGO_HOME` and `RUSTUP_HOME` set in the MCP `env` block?
5. Optional: `.locus.toml` overriding a broken `command`?
