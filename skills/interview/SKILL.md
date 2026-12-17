---
name: interview
description: Use when the user says "interview me" or "ama", or wants a loose idea or decision made clear, for example before council. Asks a few sharp questions with recommendations and ends in a clear written result. Do not start it unprompted; at most suggest it.
---

# Interview

Inspired by `ama` from [Heyra-Global/demo-plugin-marketplace](https://github.com/Heyra-Global/demo-plugin-marketplace) (MIT).
Reply in the user's language.

The goal is to find what only the user knows, so the idea can be built,
dropped or sent to council without guesswork.

## 1. Prepare

Read the idea first: the note it lives in, related notes and any code.
Anything you can find out yourself, you do not ask about. Then say in 1-2
sentences what you understood and what the interview should settle.

## 2. Ask

- 3-4 questions per round, at most 3 rounds. Most important first. Ask only
  if the answer changes what happens next.
- The first round settles the need: what problem does it solve, how often
  does it come up, and what does the user do today? Technology comes later.
- Each question has 2-4 answer options with a short consequence. Put your
  recommendation first and mark it. If you have no opinion, do not pretend.
  Do not recommend answers to facts only the user knows, such as how often
  something happens.
- Use the harness's question tool (`AskUserQuestion` in Claude Code). If
  there is none, number the questions with a/b/c options so the user can
  answer "1a, 2c".
- "Don't know" or no answer: pick the sensible option yourself and write it
  down as an assumption. Do not ask again.
- Free text wins over the picked option when they conflict.
- Push back along the way. If the answers suggest the idea is not worth it,
  say so and suggest dropping it. That is a good outcome.

Stop as soon as more answers would not change the result. One round is often
enough.

## 3. Write the result

If the user keeps project notes (for example an Obsidian vault with its own
rules), follow those rules: update the existing note, or create one from the
user's template. If the idea came from an inbox note, move its content along
and delete the inbox note only after the user agrees. If the idea is dropped,
do not create a project; write why in the original note. Without project
notes, give the result in the reply.

The result contains:
- What and why, and what "done" looks like.
- Requirements and things deliberately left out.
- Assumptions, clearly separated from what the user said.
- Open questions and next steps.

## 4. Recommend the next step

Pick one and give the reason in one line:
- **Build or try it:** small, reversible or already clear.
- **Council:** expensive to undo, security, or real doubt between solutions.
  Write the one question the council must answer under
  `## Question for council`. Do not start council until the user says so.
- **Wait or drop:** the need is too small, or something is missing.
