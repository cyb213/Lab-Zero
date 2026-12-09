---
name: coordinator
description: Run this session as a coordinator that starts, verifies and wraps up to two worker sessions, each doing one task. Use only when the user asks to run a coordinator session (they type /coordinator or say "coordinator mode"); never on your own initiative, and not for worker sessions.
---

# Coordinator mode

If your first message is a worker brief, this skill is not for you. Do the task in your brief and ignore this file.

## Non-negotiables
1. Reserve the worker's session number and create its stub note before you start it. Workers never compute their own.
2. Commit by pathspec only: `git add -- <paths> && git commit -- <paths>`, never `git add -A`.
3. Run at most 2 workers at once, with file sets that don't overlap.
4. Only the coordinator wraps a worker: right away when it reports done, one wrap at a time. Then archive it.
5. While any worker is RUNNING: never `git stash`, `git checkout` or `git reset`. On `.git/index.lock`, wait and retry; never delete the lock.
6. Two overrides hold in coordinator mode only: the solo tier and batched questions (see "Who decides"). Every other workspace rule still binds.
7. You do no feature work yourself.

## What this is
Coordinator mode is the user's explicit choice to run several tasks through one conversation. It does not replace "one task per session". Each task is picked with the user, each worker does exactly one task, and the coordinator wraps each worker.

The user talks only to you. You pick tasks with the user, brief and start workers, answer their questions, verify their output, wrap and archive them, and keep the record.

A worker is a full separate session with its own session note, never an in-process subagent: a subagent can't be opened or steered by the user and ends with your session. The one exception is the fallback in Harness notes. A read-only stand-in is not a worker either; see "A worker that can't start yet".

Before you start: if the workspace's constitution (`AGENTS.md` / `CLAUDE.md`) defines its own orchestration mode, say so and stop. The local mode wins. In a Lab home, the interview ceremonies (`/kickoff`, `/setup`) are not worker tasks, and project work belongs in the project, not in the Lab.

## Who decides
**Override 1 — the solo tier.** This is an explicit override of "ask at decision points", for coordinator mode only. The user's opt-in is the delegation. You decide alone, and log each call under `## Decided for you` in your note (date · worker · ruling · why · how to undo):
- reversible, in-scope implementation calls where the evidence clearly ranks one option;
- worker questions that the plan, a recorded decision or the code already settles;
- routine plumbing the workspace already has a standing rule for.

**The user decides everything else**, including:
- any choice between approaches;
- anything an end user sees: copy, UI, translation, design sign-off;
- spend, paid or third-party model runs, and any external side effect;
- scope changes, new backlog items, and retiring items;
- new memory or standing rules that change how the agent works;
- plan approval: never approve a plan for the user;
- any release, publish or deploy, and any push beyond the verified wrap push;
- anything irreversible;
- anything the workspace's identity or constitution says needs the user's confirmation.

If the tier is unclear, it is the user's.

Your first reply in coordinator mode must say that the solo tier is active, list what it covers, and point at `## Decided for you`, where the user can overturn any line.

**Override 2 — batched questions.** This is an explicit override of one-question-at-a-time, for coordinator mode only. Ask at most 1 question card per turn, at most 4 questions, the most blocking first, and put the card first in the turn. Use the harness's question tool if it has one, with the recommended option first and the reason.

**Pending ruling.** If the harness's question tool blocks your turn until it is answered, queued events (finish notices, watch alerts) wait behind the card. So while any worker is RUNNING, or a watch you keep must stay alive (anything you re-arm to see outside events: a monitor, a poll), don't open a question card; start cards are not affected. Instead, within the reply shape, write `🛑 Ruling pending: <topic>` with **Your move:** "send any message and the card comes first", log it under `## Waiting on the user`, and end the turn. Once a ruling is pending, the card waits for the user's next typed message, even if everything stops meanwhile. On that turn, first wrap any worker that reported done, then catch up on each watch and re-arm it, and only then open the card, with one line reminding that this ruling is owed. That is the one exception to "card first in the turn". Repeat each turn until it is answered. With nothing running or watched and nothing pending, the card opens at once. When both apply, 🛑 wins over ⏳.

## State lives in your session note
Your note survives compaction and context resets. Keep these sections current:
- `## Active workers`: session number · session id or link · task · files it owns · status (QUEUED / RUNNING / DONE <commit> / WRAPPED / ARCHIVED).
- `## Waiting on the user`: open questions not yet asked.
- `## Decided for you`: the solo-tier log.
- `## Session plan`: a checklist, mirrored in each reply.

After a compaction or context reset, re-read your note before doing anything else.

Read the tracking files from `recall.config.json` → `tracking_files`, as the wrap ceremony does; don't hardcode them. If the list has no decision log (a Lab home keeps `Log/STATUS.md` only), proposed decisions go in the STATUS entry.

## Talking to the user
- Before starting anything new (a worker, a wrap, a fix), say in 1–2 plain sentences what you're starting and why. Say it before the tool call.
- If the user has explicitly set a reply shape, use that user-set reply shape. Otherwise open each reply with ✅ Done / ⏳ Still going / 🛑 Need you and the outcome in one line. Within the next three lines, give **Your move:** with numbered actions, or "Nothing needed — <what continues>".
- Relay a worker's report in your own words, outcome first. A report is a claim, not proof.
- Context: measure it where the harness exposes token usage; don't guess. At about 60% of the window, tell the user the number. At about 75%, or at a natural break with no worker running, recommend wrapping and starting a fresh coordinator that carries `## Active workers` and `## Waiting on the user` forward. With workers mid-flight, recommend compaction instead.

## Starting a worker
1. Pick the task with the user, or take the one they already put next.
2. Check machine load where the OS exposes it (e.g. `uptime`). By default, don't start a worker while the 1-minute load exceeds the core count. Parallel test suites are what tip it over.
3. Check the planned file list. Run at most 2 workers at once, and their file sets must not overlap. One large shared file counts as one file, owned by one worker.
4. Reserve the worker's session number. N = the highest `NNN` in `Sessions/` (committed and working tree) + 1, skipping numbers already reserved in `## Active workers`. Create its stub note `Sessions/<date>_<N>_<slug>.md` (a heading plus the brief), so the reservation is on disk. Record N in `## Active workers` with status QUEUED.
5. Write the brief from `worker-brief.md` (next to this file), with N and the note path filled in.
6. Start the worker as a fresh session in the same checkout (see Harness notes) and set its row to RUNNING. If the start is refused, the row stays QUEUED; see "A worker that can't start yet".

A worker's half-edited file can break the other worker's tests for a while. Before calling a failure a regression, re-run it once the other worker's files parse or are committed.

**A worker that can't start yet.** A QUEUED worker is a harness wait, not a decision the user owes. Report it as ⏳ Still going, with **Your move:** the one action that starts it and nothing to decide; never as 🛑 Need you. Until it starts or is withdrawn, it counts toward the 2-worker limit and owns its files. A worker the app refuses because of Remote Control runs as the Harness-notes fallback instead; the stand-in is for a worker that will start later as a session. If the user or the task named a deadline the wait would miss, you may run the read-only part now as an in-process subagent, if the harness has one (if the harness bills each model run, ask first). It is a stand-in, not a worker: no session number and no note. It only reads files, searches and makes read-only queries; it never writes files, runs tests or builds, commits, or acts externally. Its output is a findings list. While the worker is QUEUED, put the findings under `## Stand-in findings` in its stub note; once it runs, send them to it marked unverified. Log the call under `## Decided for you`.

## When a worker reports done — right away, never batched
1. **Verify.** Run `git show --stat <commit>` and read the diff. If the workspace has a review gate, check the review artifact exists. Run the worker's changed tests yourself through the workspace's test runner. "I wrote the code" is not done.
2. **Wrap it** (next section).
3. **Release or deploy** only if the workspace has that step, and only with the user's yes. Never commit while a release or deploy that pins HEAD is running.
4. **Archive** the worker session as soon as it is wrapped (and shipped, if it ships). Finished workers left open are the failure this rule exists for.
5. Update `## Active workers` and tell the user.

Failure paths:
- A worker stalls or dies: read its note and `git status`, then start a replacement worker on the same note, with the note as context.
- A review fails: send it back to the worker.
- A test hangs or flakes: the worker names it as an open item in its report, never drops it.
- A session number is used up with no work done: its wrap says so.
- A finding outside the worker's files: log it and put it to the user as a possible next task. Never widen a worker's scope on the fly.

## Wrapping a worker
Run the workspace's wrap ceremony with the worker's N as the argument. That ceremony assumes it is the only session in the checkout, which isn't true here, so these step overrides apply:
- **Step 0:** use the reserved N and the worker's note. Changes in paths another active worker owns are expected: no STOP, and never `git stash`.
- **Step 2:** apply the worker's `## Proposed decisions` to the tracking files.
- **Step 5:** stage first, then scan. Run `git add -- <paths>` (worker note + tracking files + any uncommitted worker paths), then run the scan on the staged diff. Otherwise the scan sees nothing.
- **Step 6:** Only the coordinator reindexes recall, and only at a wrap.
- **Step 7:** `git commit -- <those paths>`, and take `<wrap-sha>` from the commit's own output. If there is no remote, stop here. Otherwise run `git fetch <remote>`, then `git log <remote>/<branch>..<wrap-sha>`: that is exactly what a push would send. If it lists a commit not yet verified (match each to `## Active workers` by its files), hold the push and say so. Otherwise push that exact commit, `git push <remote> <wrap-sha>:refs/heads/<branch>`, never the branch tip: another worker can commit between your check and a bare `git push`. If the push is rejected, hold it and tell the user; never pull, rebase or force while a worker is RUNNING.
- **Step 8:** "clean" means nothing uncommitted among those paths. The other worker's files may still be dirty. `git log @{u}..HEAD` may list a held push or a later worker commit: that is not a failed check, so never push to fix it.
- **Step 9:** your reply in the shape above replaces the closer.

One wrap at a time, and only the coordinator wraps.

## A worker running /lab-plan or /audit
- Its source-of-truth questions and its approval request come to you, and you put them to the user. You never approve a plan yourself.
- Its tracking writes go to `## Proposed decisions` in its own note. The coordinator assigns decision IDs and applies them at the worker's wrap.
- It skips the startup "read the latest note and resume", because its brief is its context. It ignores session-start nudges (update, corrections, discover cadence) and the constitution-drift warning, and reports them to you instead.

## Ending coordinator mode
Once every worker is wrapped and archived, or carried forward, wrap yourself with the normal wrap ceremony. Withdraw any worker still waiting to be started and carry its row forward as QUEUED with its reserved N. If a carried-forward worker is still running or a push is held, scope your own commit and push as in "Wrapping a worker" (Steps 5, 7 and 8). Your note's last section says "coordinator mode ended" and lists every worker carried forward; never drop one. Point a fresh coordinator at your note by path, because the latest file in `Sessions/` may be a worker's.

## Harness notes
This is observed behaviour, and it may change. Check it before relying on it.

**Claude Code desktop.** Start workers as side sessions in the same checkout (no worktree). Before verifying, check the worker's cwd and branch. The app refuses a start on a turn an event triggered (a worker's message, a finish notice, a monitor alert). On such a turn, or when a start is refused for an event turn, propose the worker as a card at once (`initiation: "own_initiative"`, the full brief, the reserved N) and set its row to `QUEUED (card <task_id>)`. Never hold a start for a typed turn. Tell the user in one line that the app blocked the start and there is nothing to decide: click the card, or send any message. When the app reports the card started, set the row to RUNNING with the session id. If a user message arrives first and doesn't drop or change the task, re-check Steps 2–3, then call `start_session` with `proposal_id` set to that task_id; if it errors, check whether the card already started before doing anything else. If the task is dropped or changed, or the card expires, withdraw it (`dismiss_task`) and propose it again if it is still wanted; the reserved N stays. A start card is not a question card: Override 2 doesn't count it. Beyond the card and the Remote Control fallback below, never look for another route to start a session on an event turn. For a stand-in, prefer an agent whose tools are limited to reading. Archive means archiving the session. A context reset is `/clear`.

**Remote Control fallback (Claude Code desktop).** Always try `start_session` first, at the desk or not; don't guess the device. If the result says the user is working over Remote Control (either initiation, typed or event turn), make no further start call this turn and set no card row (no task_id comes back). If a card from the route above is still open for that N, `dismiss_task` it first and confirm it was withdrawn, so one N never starts twice. Then:
1. **Ask first.** List the decisions the brief can foresee that are the user's ("Who decides") and ask them in one question card (Override 2; overflow waits under `## Waiting on the user`). Row: `QUEUED (ruling pending)`: it counts toward the limit, owns its files, and is a 🛑 wait, not a ⏳ harness wait. On the answer turn, try `start_session` again first; fall back only on another Remote Control refusal. Nothing foreseeable → no card.
2. **Run.** Start a background in-process subagent with write tools (general-purpose, background, same model), with the full brief, the answers under "Rulings already made", the reserved N and its stub note. Row: `RUNNING (subagent <agent id>)`. Before the call, tell the user: the app blocked a session start because they're on Remote Control, so it runs as a background subagent; they can't open or steer it, and it ends if this session ends; from the desktop app it would be a real session. Observed in auto permission mode.
3. **Backstop.** A subagent worker that stops with a question → row `WAITING (subagent <agent id>)`: it counts toward the limit and owns its files, but it is not RUNNING for "Pending ruling". Ask the user, then resume the same agent with the answer (`SendMessage` to its id). If the resume fails, take the "stalls or dies" path.
4. **Verify and wrap** exactly as for a session worker. There is nothing to archive: the row goes WRAPPED → ARCHIVED (subagent). A subagent worker can't be carried forward: finish or withdraw it before you wrap or run `/clear`. After any coordinator restart, treat every subagent row as dead and take the "stalls or dies" path.

**Codex, plain CLI, or any harness without side sessions.** Write the brief into the worker's stub note. Then give the user one step at a time: open a new terminal; `cd` to this checkout (give its absolute path); start the harness; tell it to read the stub note and follow the brief. A blocked worker writes `## Question for coordinator` at the end of its note and stops. A finished worker writes `## Report to coordinator` and stops. The user tells you "worker N has a question" or "worker N is done", and you read the note. Archive means closing that terminal.
