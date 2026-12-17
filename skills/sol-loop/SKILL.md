---
name: sol-loop
description: Use when the user says "sol loop". GPT Sol reviews a code change in a loop until both agents agree. Cheaper than council.
---

# sol-loop

Adapted from [t3dotgg/tstack](https://github.com/t3dotgg/tstack) (MIT). Works
with or without pull requests. The goal is to catch bugs before the user
relies on the code. Make the smallest changes that satisfy Sol, and push back
when Sol is wrong. Reply in the user's language, in plain words.

## Budget

- Default: 3 rounds. Round 1 is full. Later rounds check only changed code
  and open findings.
- Up to 5 rounds only for security, secrets, access, data loss or
  concurrency, while a blocker or should with evidence is still open. Or when
  the user asks.
- Stop early if a round returns only nits. Declined nits, fixes to comments,
  docs or formatting, and deleting redundant tests need no new round.
- One reviewer. Sol must not start subagents.
- Keep a ledger: id, severity, outcome. Never guess.

## 1. Scope

Run `git status --short`. Do not stash, discard or include unrelated changes.
Limit the review to the change's files if they separate cleanly. Otherwise
stop and ask.

Find the base. Run `git fetch origin` first if the repo has a remote
(`git remote`):

- Pull request: `git merge-base HEAD origin/<base branch>`.
- Committed but not pushed (remote only): `git merge-base HEAD origin/<default branch>`.
- Uncommitted changes only: `HEAD`.
- The user names a commit or a time: use it.

The change runs from the base to the working tree, including untracked files.
If the repo has hooks or timers that commit automatically, commit the change
first and review a fixed range (`git diff <base>..<sha>`). Auto-commits during
the loop are not Sol's. Commit fixes before the next round and use a new end
sha. Otherwise use the same diff command in every round. State the intent and
what is out of scope in 1-2 sentences. Run the project's tests or checks. Do
not send code the change itself has broken. Note missing or already failing
checks in the brief.

## 2. Start Sol

In T3 Code: call `orchestrator_capabilities` and pick the latest GPT Sol
(Codex), unless the user names a version. Do not hardcode an id. Use
`delegate_task` every round (`role: "review"`, `mode: "async"`, high reasoning
effort). Save the `taskId`. New `clientRequestId` per round. Do not use
`t3_thread_send`, `create_threads` or `t3_thread_launch` for review.

Outside T3 Code: use a subagent that runs Sol. If nothing can run Sol, say so.
Do not substitute another model.

Do not edit the files while the review runs. Wait for the notice, do not
poll, and do not start a second reviewer. A timeout, an error or no reply is
not approval. On failure: cancel and start over with the ledger.

Brief for round 1 (T3 children get no history):

```
Review only. Do not edit, commit, push or start subagents.
Repo: <abs path> Base: <sha> Intent: <intent> Out of scope: <scope> Checks: <results>
See: git diff <base> [-- <paths>]; git status --short (read untracked files).
Read the surrounding code. Find bugs, broken callers and mismatches with the intent.
Skip style unless it hides a bug. Favor the smallest change.
Flag code, guards or redundant tests the intent does not need (say whether to
delete, trim or fold them). Do not ask for tests on rare cases or nits. Ask for
a test only if you can name the realistic future regression and why current
checks miss it. Other paths, rare cases, small perf and extra compatibility: nits.
Secrets, tokens or personal data that can end up in git or logs: always at least should.
blocker = the intended case is broken. should = a real bug the user will hit. nit = the rest.
Every blocker and should needs evidence: a command you ran with its output,
or an exact quote from file:line. Without evidence it is a nit.
Reply:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <claim>. Evidence: <command + output or quote>. Fix: <...> (stable ids)
```

## 3. Handle findings

Only proven findings count. A blocker or should without evidence is treated
as a nit. Check the evidence yourself: rerun the command or read the line. If
it does not hold, reject the finding with your own output.

Judge every finding and its severity yourself. Another path, a rare case or a
small cost is a nit, whatever its label. So is a bare "add a test" that does
not clear the project's testing bar.

- Agree: smallest fix. Prefer deleting or narrowing over a new lock, cache,
  helper or option. Prove the fix (repro, throwaway test or runtime check).
  Keep a permanent test only if it clears the project's testing bar, and
  delete throwaway tests afterwards. Never add tests just to satisfy a nit.
- Disagree: say why, with evidence (file:line, test, output).
- Out of scope or nit: decline in one line and note it as a follow-up.

Update the ledger. Rerun checks and `git diff --shortstat <base>`. If review
grew the diff, cut first. If it still grows noticeably, stop and ask the user
before doing more. Do not agree just to end the loop.

## 4. Next round

Start a new round only if budget remains and a blocker or should is open,
behavior code changed, or the approval does not cover the current diff. Use a
fresh `delegate_task`. Send the round 1 brief, the ledger (`fixed:` /
`disagree:` / `declined:` + evidence), the same base diff and the change since
the last round. Ask Sol to look only at open ids and changed code, and to mark
each old id `resolved` or `still open: <reason>`.

## 5. Stop

Agreed: APPROVE on the current diff, no open blocker or should, and no concern
of your own. Stuck: an item is still disputed after two replies, or the budget
is spent. Show both sides in 2-3 lines and let the user decide. A spent budget
is not approval.

Do not push during the loop, and commit only if the repo auto-commits (see
section 1). After agreement, follow the user's normal finishing routine if
their instructions define one (commit, review what goes out, push if the repo
has a remote). Otherwise push only if the user asked. Put in the commit
message or PR description: `Reviewed with sol-loop: <N> rounds, <model>,
approved`.

Report: rounds, model, what Sol changed, diff size before and after, fixed
and declined findings with reasons, and whether anything was pushed.
