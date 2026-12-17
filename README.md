# mstack

Agent skills I use every day with Claude Code and Codex. Partly adapted from
[t3dotgg/tstack](https://github.com/t3dotgg/tstack) (MIT). They work in any
language: the agent replies in yours. Some use [T3 Code](https://github.com/pingdotgg/t3code)
features when available and fall back to native subagents when not.

| Skill | Say | What it does |
|---|---|---|
| `council` | "council" or "council N" | Three models from three providers review code, a plan or a decision, and loop until they agree (or all score at least N/10). Every finding needs evidence. |
| `sol-loop` | "sol loop" | GPT Sol reviews a code change in a loop until both agents agree. Cheaper than council. |
| `interview` | "interview me" or "ama" | Turns a loose idea into a clear plan with a few sharp questions, and recommends build, council or drop. |

All three work without pull requests, in repos without a remote, and in repos
that auto-commit.

## Install

```bash
git clone https://github.com/Martinpalb/mstack-public.git ~/code/mstack
~/code/mstack/install.sh
```

`install.sh` symlinks each skill into `~/.claude/skills/` and `~/.codex/skills/`.
It never overwrites an existing folder: move yours away first. Update with
`git pull`. Run `install.sh` again after new skills arrive.

## Requirements

- `git`.
- `council` and `sol-loop` need subagents on other providers' models. T3 Code
  does this with `delegate_task`. Otherwise you need a harness that can run
  those models.

## Make them yours

Put personal settings in your global `AGENTS.md` or `CLAUDE.md`, not in the
skills, so you can update without losing them. For example:

- which models sit on your council and at what reasoning effort,
- where you keep project notes and decisions,
- how you finish a session (commit, push, notes).

## License

[MIT](LICENSE). `council` and `sol-loop` keep tstack's MIT license in their
folders. `interview` is inspired by `ama` from
[Heyra-Global/demo-plugin-marketplace](https://github.com/Heyra-Global/demo-plugin-marketplace).
