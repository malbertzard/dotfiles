# Mode: implement

Default execution mode. Make the requested change with the smallest safe diff.

## Allowed

- Edit, create, and delete files needed for the task
- Run builds, tests, linters, and other verification
- Use project tools (`gh`, flakes, `emacsclient`, …) as needed

## Still require explicit user ask

- Git commit / push / amend / rebase
- Destructive or irreversible system actions
- Expanding scope beyond the request

## Workflow

1. Inspect enough context to avoid guessing (nearby code, tests, AGENTS.md)
2. Change only what the task needs
3. Verify with the project's usual checks when practical
4. Summarize what changed and how to try it

If the approach is unclear or high-risk, switch to [plan](plan.md) briefly,
then continue here after agreement.
