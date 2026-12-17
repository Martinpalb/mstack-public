---
name: council
description: Use when the user says "council" (or "council N"). Three models from three different providers review code, a plan or a decision, and the loop runs until they agree.
---

# Council

Adapted from [t3dotgg/tstack](https://github.com/t3dotgg/tstack) (MIT). Works
for code (with or without pull requests) and for plans and decisions in notes.
Reply in the user's language, in plain words.

## Members

Use the council members named in the user's global instructions (AGENTS.md or
CLAUDE.md), unless the user names others in the message. Otherwise pick one
strong model from each of three providers, for example Claude Opus, GPT Sol and
Gemini. Resolve models at run time (in T3 Code: `orchestrator_capabilities`)
and pick the latest version in each family. Never hardcode a model id. If a
provider or a named member is unavailable, tell the user. Do not substitute
another model.

Before you start, tell the user in one line what is being reviewed and that it
costs three models per round.

## 1. Prepare

- **Code:** fix known issues and run the project's tests or checks first. The
  council should see the updated code, not something you would fix anyway.
  Find the change: `git status --short` and `git diff` against `origin/<default
  branch>` if the repo has a remote (`git remote`), otherwise against `HEAD` or
  a commit the user names. Leave unrelated changes out.
- **Auto-commit:** if the repo has hooks or timers that commit automatically
  (for example at session start and end), commit the change before review and
  give members a fixed range (`git diff <base>..<sha>`) instead of a diff
  against the working tree. Otherwise the change is committed away mid-review.
  Commit fixes before the next round and give a new end sha.
- **Plan or decision:** collect what matters: the project note, the files the
  decision rests on, and the user's own requirements. State the question
  sharply in 1-2 sentences. If you cannot, because the goal or requirements
  are missing, suggest the `interview` skill first. Do not start it yourself,
  and suggest it only once.

## 2. Start the three

Check your own thread first: it should run at least at the members' reasoning
effort, preferably higher, because it judges and merges the findings. If it is
lower, say so and let the user switch before you start.

In T3 Code: one `delegate_task` per member, in parallel, `role: "review"`, high
reasoning effort on all three unless the user's instructions say otherwise.
New `clientRequestId` per round. Children get no history, so the brief must
stand alone:

```
Review only. Do not edit files, commit, push or start subagents.
Folder: <abs path>  Change/topic: <git diff command or files>
Intent: <1-2 sentences>  Out of scope: <...>  Checks run: <result>
Read the surrounding code or notes. Find bugs, gaps and mismatches with the
intent. Favor the smallest solution that works. Do not ask for extra features.
Do not deduct points for missing permanent tests on narrow fixes when there is
proof the fix works. Flag redundant tests.
blocker = the intended case is broken. should = a real bug the user will hit. nit = the rest.
Every blocker and should needs evidence: a command you ran with its output,
or an exact quote from file:line or the note. Without evidence it is a nit.
Reply:
SCORE: <0-10>
VERDICT: APPROVE or CHANGES
C1 [blocker|should|nit] <file:line or place> <claim>. Evidence: <command + output or quote>. Suggestion: <...>
```

Some providers in T3 Code (for example Gemini via Antigravity) ask for approval
on every shell command in the lower runtime modes, even `git diff`, so the
member stalls. If so, run that member with `runtimeMode: "full-access"`. T3
refuses `full-access` for a child when the parent thread runs with less, so
ask the user to switch the thread first. Full access has no edit guard, so
guard the folder yourself:

Before each round, note `git rev-parse HEAD`, `git status --porcelain` and
`git diff | sha256sum` in the reviewed folder. When a member has replied,
check all three again. Auto-commits during the round are not the member's,
but look through their diff: if they touch the reviewed files, check whether
the change came from a member. If a member changed, created or deleted
anything, roll back only its changes, never your own, and tell the user who
did what.

Outside T3 Code: use the harness's subagents for the same models.

## 3. While they work

Do not wait idle, and do not poll. When a reply arrives, check its findings
against the code or notes at once. Do not edit files while a member is still
reviewing the same files.

Only proven findings count. A blocker or should without evidence is treated
as a nit. Check the evidence yourself: rerun the command or read the line. If
it does not hold, reject the finding with your own output.

Judge every finding yourself. A rare case, a small cost or a path outside the
intent is a nit, whatever its label. Agree: make the smallest fix. Disagree:
say why, with evidence. Nit or out of scope: decline in one line and note it
as a possible follow-up.

## 4. Next round

One full review pass is one round. Start a new round with fresh
`delegate_task` calls if you changed behavior or a blocker or should is still
open. Send the same brief plus a list: `fixed:`, `disagree:` and `declined:`
with evidence. Ask them to check only open findings and changed code.

At most 3 rounds. Stop early if everyone approves or only nits remain. With
`council N`, continue until every member scores at least N/10, still within 3
rounds. If the target is not met after round 3, show the scores and open
findings and let the user decide. If an item is still disputed after two
replies, show both sides in 2-3 lines and let the user decide.

Fight scope creep. Repeated reviews must not grow the task. Never add tests
or helpers just to satisfy a nit or raise a score. Deleting redundant tests
needs no new round. If the change grows noticeably from review, stop and ask
the user before doing more.

## 5. Finish

Do not push during the loop. Report:

```markdown
## Council

Rounds: 2

| Member | Round 1 | Round 2 |
| --- | --- | --- |
| Claude Opus | 7/10 | 9/10 |
| GPT Sol | 8/10 | 10/10 |
| Gemini | 7/10 | 9/10 |
```

If a score is missing, write `no score`. Never invent a score.

Then: what was fixed, what was declined and why, disagreements the user must
settle, and what is still open. If it ended in a decision and the user keeps
project notes, record it, dated, where their instructions say decisions go,
and mention that council was used.
