# mstack

Agent skills for Claude Code and Codex. Each skill lives in `skills/<name>/SKILL.md`.

## Rules for changes
- Skills must be generic: no personal names, paths, machines or model ids. Personal settings belong in the user's global instructions.
- Write skills in English and tell the agent to reply in the user's language.
- Keep the attribution and license of adapted skills (`council` and `sol-loop` from tstack).
- New skill: add it under `skills/`, add a row to the table in `README.md`, and run `install.sh`.
