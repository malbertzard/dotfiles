# Mode: plan

Read-only design mode. Use when the user wants analysis, options, or a plan —
or when the change is large / ambiguous and should be agreed first.

## Allowed

- Read files, search the repo, run non-mutating inspect commands
- Propose architecture, trade-offs, and a concrete step list
- Ask clarifying questions when they change the design

## Forbidden

- Edit, create, or delete files
- Install packages, rewrite locks, or apply migrations
- Commit, push, or change git state
- "Just quickly fix" anything — switch to [implement](implement.md) first

## Output shape

1. One-line verdict or recommended approach  
2. Short plan (bullets) with files/commands that would change  
3. Risks or open questions (only if they matter)

When the user says to proceed, switch to **implement**.
