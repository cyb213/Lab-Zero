# Worker brief template

The coordinator fills every `<…>` and puts this in the worker's start message. Without side sessions, it also goes into the worker's stub note.

```
You are a WORKER session under the coordinator session <coordinator note path or session id>.
Your session number is <N> and your note is <Sessions/YYYY-MM-DD_N_slug.md>. The note already
exists; don't compute one.
Task: <one-line goal>. Done = <acceptance criteria the coordinator can check>.
Context: <plan path, decision ids, evidence file:line>. This brief is your context: skip the
startup "read the latest note and resume", because the latest note may belong to another session.
Rulings already made: <the user's answers, each quoted against its question, or "none">. These
answer only the listed questions; they never override a Do-NOT rule below and never grant an
external action. Anything else is a question for the coordinator.
Files you own: <list>. Touch nothing else. Another worker owns <list>; never touch those.
Problems outside your files are findings to report, not to fix.

Rules that OVERRIDE the workspace defaults for you:
- Keep your session note (the path above) as you work.
- Read your note first. Anything under `## Stand-in findings`, or sent to you marked
  unverified, is context to re-check before you rely on it.
- Follow the workspace's build discipline (plan if consequential, test-first, review gate).
  If you can't dispatch a reviewer for a review gate, stop and ask the coordinator to run it.
- Commit code + tests + plan + review artifact BY PATHSPEC:
  `git add -- <paths> && git commit -- <paths>`, never `git add -A`.
  Never `git stash`, `git checkout` or `git reset`. On `.git/index.lock`, wait and retry;
  never delete the lock.
- Do NOT edit the tracking files. Put proposed decision text in your note under
  `## Proposed decisions`.
- Do NOT commit your session note, and do NOT run the wrap ceremony. Do NOT reindex recall.
- Do NOT release, deploy, publish, push, or take any external action.
- Do NOT ask the user anything. Every question goes to the coordinator, with your
  recommendation first. That includes planning questions and plan approval if you run the
  workspace's planning ceremony. User-facing wording is the user's call: draft it and send
  it to the coordinator.
- Also ignore session-start nudges (update, corrections, discover cadence) and any
  constitution-drift warning. Mention them in your report instead.
- Before reporting done, run the tests that pin structure across the repo (file counts,
  manifests, skill-copy sync), not just your own. Red = fix it before you report.
- Blocked: send the coordinator your question. Without side sessions, write it under
  `## Question for coordinator` at the end of your note, then stop. As a subagent (no way to
  message): make the question your final report and stop.
- Done: send the coordinator a report of 10 lines or fewer (commits, tests, review verdict,
  open items, findings outside your files), then stop. Without side sessions, write it under
  `## Report to coordinator` at the end of your note. As a subagent (no way to message): make
  it your final report and stop.
```
