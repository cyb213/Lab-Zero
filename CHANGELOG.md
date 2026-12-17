# Changelog

All notable changes to Lab Zero. Newest first. Versions follow [semantic versioning](https://semver.org).

This file is what `update.sh --check` reads to show you what's new in a release — so each entry is a short, user-facing summary of what changed, not an internal commit log.

## v1.29.0 — 2026-12-17

**Updating to this release:** one `bash update.sh` run refreshes the session-start recall hook, `/review-corrections` and `/discover-skills` in your Lab and in each project. No hand edits.

- **Session-start reminders no longer read as "do this now".** The `[corrections]` and `[discover]` lines now say: once the user's task is done, suggest running `/review-corrections` (or `/discover-skills`) in its own session. Before, "run `/X`" could be read as an order to do it ahead of your request, since the agent can start both skills itself. Expect the agent to offer the ceremony at the end of a session when one is due, instead of mostly ignoring the reminder. Both skills now say to run when you accept that suggestion, or whenever you ask.

## v1.28.0 — 2026-12-09

**Updating to this release:** one `bash update.sh` run refreshes the updater itself, `/wrap`, and the session-start recall hook in your Lab and in each project. No hand edits.

- **`update.sh` no longer rebuilds your whole recall index on every update.** It now updates the index for changed files only. A full rebuild runs only when the update changed the indexer code, when `pip --upgrade` installed a different fastembed version, or when an earlier full rebuild didn't finish (tracked in `.lab/reindex-force-pending`). This applies to both the Lab and the project updaters.
- **You can see reindex progress.** A header line says which kind of reindex runs and why, and the indexer's own progress lines follow. If the reindex fails, you get one `WARN` with the command to rerun, and the update itself still succeeds. With no `.venv`, you get one "recall: not set up here" line instead of a hidden failure.
- **The self-update's second pass reuses the first pass's exact version.** It makes no second network call, so a release published mid-update can't mix two versions. This takes effect from the update after you're on this version.
- **Smaller fixes.** `/wrap` only pushes when the repo has a remote; before, a repo with no remote printed `fatal: No configured push destination` at every wrap. The `/discover-skills` nudge no longer counts `Sessions/_template.md` as a session note. The Lab updater only prints the `/plan` → `/lab-plan` cleanup hint while `.claude/skills/plan` still exists.

## v1.27.0 — 2026-12-09

**Updating to this release:** one `bash update.sh` run refreshes the `/coordinator` ceremony in your Lab and in each project. No hand edits.

- **`/coordinator` now works from your phone.** Over Remote Control, the Claude Code desktop app can refuse to start any session, so the card from v1.26.0 doesn't help either. When the app gives that reason, the coordinator first asks you, in one card, the decisions it can already see coming for that worker. Then it runs the worker as a background helper inside its own session, with the same brief, session number and note, and checks and wraps it as usual. You can't open or steer that helper, and it ends if the coordinator's session ends. If the helper hits a question nobody foresaw, it stops, the coordinator asks you, and the same helper carries on with your answer. Back at the desk, workers start as real sessions again. On Codex and plain terminals, nothing changes.
- **A question no longer freezes a running coordinator.** In the desktop app, an open question card holds the coordinator's turn until you answer it. Anything it watches, and any worker that finishes in the meantime, waits too. Now, while a worker runs or a watch is live, the coordinator writes "🛑 Ruling pending" and ends its turn instead. Your next message first gets finished workers wrapped and watches caught up, and then the card comes. One gap remains: if you send a message and walk away, that card blocks again until you answer it.

## v1.26.0 — 2026-12-08

**Updating to this release:** one `bash update.sh` run refreshes the `/coordinator` ceremony in your Lab and in each project. No hand edits.

- **`/coordinator` no longer stalls a worker the app won't start.** In the Claude Code desktop app, a session can't be started on a turn that a notification or another session's message triggered. That covers most of a coordinator's turns. Before, the coordinator then waited for your next message and made the wait look like a decision you owed. Now it puts the worker up as a card right away and tells you in one line that there is nothing to decide: click the card or send any message. Your next message starts it too, unless it drops or changes the task. A waiting card counts as one of the two workers, so a late click never makes a third. A card left at the end of coordinator mode is withdrawn and carried forward.
- **New: a read-only stand-in when a deadline is at stake.** If you or the task named a deadline that waiting for the worker would miss, the coordinator may run the reading part now as a helper inside its own session. The helper only reads, searches and makes read-only queries. It never writes, tests, builds or commits. Its findings go to the worker marked unverified, and the worker re-checks them before relying on them.

## v1.25.0 — 2026-12-08

**Updating to this release:** one `bash update.sh` run adds the new `/coordinator` ceremony to your Lab and to each project, and refreshes the README and the drift check's baseline. There is one optional hand edit in your own `AGENTS.md`, described below.

- **New: `/coordinator`, an opt-in way to run several tasks from one conversation.** You talk to one session, the coordinator. It starts up to two worker sessions, each doing exactly one task on its own files, answers their questions, checks their work, and wraps each one as soon as it's done. Nothing changes for a session that doesn't start it, and "one task per session" still holds for every worker. While the mode is on, the coordinator makes small, reversible, in-scope calls on its own and logs each one in its session note, where you can overturn it. It also asks you up to four questions at once instead of one at a time. Choices between approaches, anything a user sees, spending, scope, plan approval, releases and pushes beyond its own wrap stay yours. It reserves each worker's session number up front, commits only the worker's own files, and pushes only the exact commit it has checked, so two workers in one folder don't collide and one worker's unchecked commit never goes up with another's wrap. It works best with side sessions in the Claude Code desktop app; on Codex or a plain terminal, it walks you through starting each worker in its own terminal, and workers leave their questions and reports in their session notes.
- **The one-task-per-session rule names the exception.** The `AGENTS.md` line and the seeded "One task per session" memory now say that a coordinator session you start with `/coordinator` is the exception. A fresh Lab gets the new seed file; your own memory is never changed by an update.

**Your AGENTS.md (optional).** After updating, the drift check names the changed line. If it still reads exactly the old text, you can replace it.

In your Lab's `AGENTS.md`:

- old: `` - **One task per session**, then `/wrap`. Don't batch tasks or auto-start the next from a backlog. ``
- new: `` - **One task per session**, then `/wrap`. Don't batch tasks or auto-start the next from a backlog. Exception: a coordinator session the user starts with `/coordinator` runs several tasks, each picked with the user; each worker does one task and the coordinator wraps it. ``

In each project's `AGENTS.md`:

- old: `` - **One task per session**, then `/wrap`. ``
- new: `` - **One task per session**, then `/wrap`. Exception: a coordinator session the user starts with `/coordinator` runs several tasks; each worker does one task and the coordinator wraps it. ``

**If you use Codex, re-run the harness wiring after you edit `AGENTS.md`**, not before. Codex reads `AGENTS.override.md`, a copy of `AGENTS.md` made at wiring time, so it keeps the old line until you re-wire: `LAB_BOOTSTRAP_SKIP_ENGINE=1 bash <your workspace>/bootstrap.sh --harness <your harness set>`.

## v1.24.0 — 2026-11-28

**Updating to this release:** one `bash update.sh` run. No hand edits: every file below is machinery. If you use Codex, re-run the harness wiring afterwards so its `lab-reader` helper picks up the new text (`update.sh` prints the exact command).

- **`/wrap` follows a reply shape you set yourself.** If your own instructions explicitly set a shape for wrap or status replies (a Claude Code output style that names `/wrap`, for example), that shape now decides the wrap reply's order and sections, and whether it ends with one recommendation and a question. What never bends: every action the wrap confirmed is listed in the reply, nothing unconfirmed is claimed, and bad news stays in. A recommendation stays in the reply and never goes into your tracking files. Without such a shape, `/wrap` works exactly as before. Output styles are a Claude Code feature, so on Codex the wrap keeps its default shape.
- **`/discover-skills` and `/audit` are shorter.** Their closing "don't produce these" lists repeated rules already stated earlier in the same skill, so the repeats are gone; every rule still applies. `/discover-skills` also no longer calls its transcript rule a "v1" limit with a future plan: it's simply the rule.
- **The `lab-reader` helper no longer has a fixed 30-line limit on citations.** It now cites as many lines as the answer needs and no more, because its reply lands in your agent's context.

## v1.23.1 — 2026-11-28

**Updating to this release:** one `bash update.sh` run refreshes the README and the drift check's baseline. There is one hand edit in your Lab's own `AGENTS.md`, described below. v1.23.0 said nothing in your own `AGENTS.md` changes; that missed the line this release fixes.

- **Your Lab's `AGENTS.md` no longer says both harnesses ask before acting.** v1.23.0 corrected this claim in PERMISSIONS.md and the README, but the Permissions bullet in your Lab's `AGENTS.md` still made it. That's the file your agent reads every session. Claude Code v2.1.283 or later starts interactive sessions in `auto` mode, and Codex's default preset edits inside the workspace without asking. The bullet now says each harness keeps its own defaults and points to PERMISSIONS.md for what each one does.
- **The README no longer says shell writes are gated by command approval.** The file-protection hook guards the structured edit tools, not raw shell. Whether a shell write is stopped depends on your permission settings, and by default neither harness asks first.

**Your AGENTS.md.** After updating, the drift check names the line that changed. Projects aren't affected; only your Lab's `AGENTS.md` carries this bullet. If the line still reads exactly the old text, replace it:

- old: `- **Permissions (Claude Code + Codex):** Lab Zero ships no permission overrides — both harnesses ask before acting by default, which is the safe choice. If you also run Codex and want to match a posture across them, see [PERMISSIONS.md](PERMISSIONS.md) (a by-hand orientation map; nothing is auto-translated).`
- new: `- **Permissions (Claude Code + Codex):** Lab Zero ships no permission overrides, so each harness keeps its own defaults, and the two differ. [PERMISSIONS.md](PERMISSIONS.md) says what each does out of the box and how to match a posture across them by hand (nothing is auto-translated).`

**If you use Codex, re-run the harness wiring after you edit `AGENTS.md`**, not before. Codex reads `AGENTS.override.md`, a copy of `AGENTS.md` made at wiring time, so it keeps the old line until you re-wire: `LAB_BOOTSTRAP_SKIP_ENGINE=1 bash <your workspace>/bootstrap.sh --harness <your harness set>`.

## v1.23.0 — 2026-11-28

**Updating to this release:** one `bash update.sh` run refreshes the README, PERMISSIONS.md, `bootstrap.sh`, `lab doctor` and the file-protection hook (`.claude/hooks/protect-files.sh`). Nothing in your own `AGENTS.md` changes, and Codex needs no re-wire for this release. The new Codex trust text in `bootstrap.sh` shows the next time you run it. Two optional hand edits are described under **Your own files** below.

- **The Codex trust guidance was wrong on current Codex, and is fixed.** `bootstrap.sh` and the README said there's no hook-trust bypass flag and that interactive approval is the only reliable path. On Codex 0.172.0 that's false. The guidance now describes two trust layers. The **project** layer: trust it when Codex asks, or with `codex exec --trust`, which is a lasting change (the README says how to undo it). The **hook** layer: the `/hooks` review, or `--dangerously-bypass-hook-trust` for a single run, which Codex itself marks dangerous. Interactive approval is still the recommended path, and Lab Zero never sets either flag for you. `lab doctor`'s Codex hint now names both layers.
- **The Codex "live-tested" stamps are refreshed.** Re-checked live, headless, on Codex 0.172.0. An untrusted project still loads your identity and the ceremonies, but none of `.codex/`. With project trust, the helper agents load: `lab-reader` answers by name, and `/lab-plan` picks `lab-reviewer` on its own. With hook trust as well, recall's session-start context injects, and the file-protection hook blocks an `apply_patch` edit to `.env`.
- **PERMISSIONS.md is re-checked against the current docs.** The biggest fix: it used to say that if you change nothing, both harnesses ask before acting. That's no longer true. Claude Code v2.1.283 and later starts interactive sessions in `auto` mode, and Codex's default preset edits inside the workspace without asking. The page now says what each harness does out of the box and lists Claude's current modes. It drops Codex's retired `untrusted` approval value, mentions Codex's experimental command rules, and points to the Codex docs' new address.
- **The file-protection hook now fails closed, and a gap in it is fixed.** Any edit bigger than about 128 KB used to crash the check on Linux before it ran, so a large write to `.env` went straight through. The check now gets the edit on its input, so every size is checked. And if the check itself can't run (Python missing or broken), the edit is refused instead of let through. The message names the problem and tells the agent to ask you, not to work around it through the shell.
- **New clones and new projects: the hooks find their folder on their own.** `.claude/settings.json` now uses `${CLAUDE_PROJECT_DIR}` instead of an absolute path, so a moved folder, or a project cloned somewhere else, keeps working in Claude Code without a re-wire. The file-protection hook also sets `"onFailure": "block"`, so if Claude Code can't start it at all, the edit is refused. That needs Claude Code 2.1.295 or later; older versions ignore it. Codex gets its own copy with absolute paths and without that setting, exactly as before. After moving a folder you use with Codex, re-run `bootstrap.sh` and approve the hooks again in `/hooks`.

**Your own files (optional).** `update.sh` never touches `.claude/settings.json` or `CLAUDE.md`, so existing installs keep their absolute paths. That still works. To get the new behaviour, run `update.sh` first, then edit `.claude/settings.json` by hand. In each of the four hook commands, replace your folder's absolute path with `${CLAUDE_PROJECT_DIR}`. On the `protect-files.sh` hook, add `"onFailure": "block"` next to `"command"`. If you use Codex, re-run `bootstrap.sh --harness claude,codex` afterwards; Codex needs no new approval, because its copy doesn't change. One line of `CLAUDE.md` changed too (the Lab's and a project's): the **Automation** bullet now says the hooks use `${CLAUDE_PROJECT_DIR}` and that a check that can't run refuses edits. The drift check names it, and you can copy it across if you like.

## v1.22.0 — 2026-11-27

**Updating to this release:** one `bash update.sh` run is enough. It refreshes the helper agent and `/review-corrections`. Two lines in your own `AGENTS.md` also changed, and the updater never edits that file. See **Your AGENTS.md** below to copy them across.

- **`lab-reviewer` now runs at `medium` effort, not `high`** (Claude Code only). Anthropic's guidance for Opus 5.5 is that `medium` matches or beats the previous Opus at `high`, and `high` had never been measured against it. On Codex nothing changes: the generated helpers pin no effort and inherit your session's.
- **The communication rule no longer sets a sentence-length number.** "Keep sentences short — one idea each, rarely past about 25 words." is now "Write short, full sentences, one idea each. Use flowing prose where ideas connect, and bullets for separate items." Current models follow style limits closely, and a word cap tends to make their prose choppy. The rest of the block is unchanged.
- **Test-first now reads as this workspace's requirement, not a suggestion.** Some current models skip new tests unless the repo requires them. The scope is the same as before: only where behavior is checkable.
- **`/review-corrections` writes scoped memories.** It now distills a correction into the rule, when it applies, and why, instead of a bare "always/never". Its worked example changed to match. Memories you already have are untouched.
- **New installs only: the starter TDD memory matches the new wording.** It drops "lean" and keeps the exception for throwaway spikes and pure exploration, now stated as the rule's scope. Existing memory is never re-seeded.

**Your AGENTS.md.** After updating, the drift check names the lines that changed. Replace each one exactly:

- **In your Lab and in every project** — the communication block:
  - old: `Keep sentences short — one idea each, rarely past about 25 words.`
  - new: `Write short, full sentences, one idea each. Use flowing prose where ideas connect, and bullets for separate items.`
- **In each project** — the test-first line:
  - old: `**lean test-first** (TDD) wherever behavior is checkable — a failing-then-passing test is the proof, not eyeballing.`
  - new: `**test-first is required here** (TDD) wherever behavior is checkable — write the failing test before the code; a failing-then-passing test is the proof, not eyeballing.`
- **In your Lab** — the test-first line:
  - old: `**Lean test-first** where behavior is checkable.`
  - new: `**Test-first is required here** where behavior is checkable — write the failing test before the code.`

Your Lab's `template/AGENTS.md`, which new projects are stamped from, refreshes itself with `update.sh`. **If you use Codex, re-run the harness wiring after you edit `AGENTS.md`**, not before. Codex reads `AGENTS.override.md`, a copy of `AGENTS.md` made at wiring time, so it keeps the old lines until you re-wire: `LAB_BOOTSTRAP_SKIP_ENGINE=1 bash <your workspace>/bootstrap.sh --harness <your harness set>`.

## v1.21.0 — 2026-09-26

**Updating to this release:** from v1.20.0, one `bash update.sh` run is enough. From an older version, follow the v1.20.0 note below (two runs), because your current updater predates the one-run fix. If you use Codex, re-run the harness wiring afterwards — from this release on, the updater prints the exact line (see below).

- **The two helper agents now work on Codex too.** `bootstrap.sh --harness …,codex` generates Codex versions of `lab-reader` and `lab-reviewer` as `.codex/agents/lab-reader.toml` and `.codex/agents/lab-reviewer.toml`, from the same `.claude/agents/lab-zero/` files Claude Code uses. Like the rest of `.codex/`, they're generated on your machine and git-ignored — nothing new is committed. Three limits, stated plainly:
  - **Read-only by instruction only.** On Claude Code the helpers are limited to read/search tools. On Codex, a helper runs with your session's permissions, and Lab Zero sets no sandbox for it (it ships no permission settings on either harness). Its instructions tell it not to edit or run state-changing commands; nothing enforces that.
  - **Codex starts a helper only when asked** — by you, or by a skill or project instruction. In our live test, `/lab-plan`'s review step picked `lab-reviewer` on its own; for `lab-reader`, ask for it by name.
  - **Trust the project first.** In an untrusted project Codex loads none of them — the spawn tool doesn't even offer an agent type. A one-off `-c projects.…trust_level` override on the command line was not enough in our test; the project's trust entry in `~/.codex/config.toml` was.

  They inherit your session's model and reasoning effort (no model or effort is pinned). Each generated file's first line says it was generated and names its own path. Re-wiring overwrites or removes only files whose first line names them, and dropping Codex removes only those. A file you wrote yourself under the same name is left alone, with a warning. To customize a helper, copy it to a new name — the copy is yours and is never touched. **Live-tested on `codex-cli 0.153.4`** (model `gpt-5.6-sol`): `lab-reader` answered by name with correct `file:line` citations, and `/lab-plan` spawned `lab-reviewer` (confirmed in Codex's own session log as `agent_role: lab-reviewer`), which inherited the session's model, effort and sandbox. Codex's agent format may still change.
- **The helpers' own instructions no longer name Claude-only tools.** They said "the toolset is Read, Grep, and Glob only", which isn't true on Codex. They now say: read, search, and list files — no edits, no fixes, no state-changing commands.
- **Both updaters tell Codex users exactly how to re-wire.** The Codex layer is git-ignored, so `update.sh` never refreshes it. When your `.lab/harnesses` includes `codex`, the updater's last lines now print the exact command, with an absolute path and your recorded harness set, e.g. `LAB_BOOTSTRAP_SKIP_ENGINE=1 bash /path/to/bootstrap.sh --harness claude,codex` (wiring only — no reinstall, no reindex). The project updater's old hint was relative and said `--harness codex`, which would have dropped Claude from a `claude,codex` workspace's recorded set; it's replaced. The Lab's updater had no hint at all.
- **The agent can now start `/audit`, `/discover-skills` and `/review-corrections` itself.** They carried `disable-model-invocation: true`, which Codex ignores — so on Codex they were already model-invocable, while on Claude Code the flag also blocked the agent from starting them even when you asked for one. The flag is gone, so both harnesses behave the same, like `/lab-plan` and `/bro` already did. You can still run each by name as before. One side effect: the session-start reminders ("run `/review-corrections`…", "run `/discover-skills`…") may now lead the agent to start that ceremony itself at the start of a session.
- **Calmer wording in `/wrap` and `/discover-skills`.** Recent models (GPT-6 Astra and current Claude alike) can over-react to capitalized, emphatic instructions. `/wrap`'s drift-gate line, its two "do NOT"s, `/discover-skills`' worthiness bar, its anti-pattern heading, and its description now say the same things in plain case. The two real stop-gates in `/wrap` and the one `NEVER` in `/review-corrections` are unchanged.

## v1.20.0 — 2026-09-25

**Updating to this release: run `bash update.sh` twice.** This release adds a new machinery folder, and the `update.sh` you already have only learns about new folders from the copy it downloads — so the first run fetches the new updater and the second run delivers the rest. **In a graduated project, commit between the two runs** (`git add -A && git commit -m "lab-zero update"`) — otherwise the second run lists the first run's files as uncommitted changes about to be overwritten; that warning is harmless here, and pressing Ctrl-C at it stops the lanes from arriving. After the first run, `--check` already reports v1.20.0, so check the result instead: `ls .claude/agents/lab-zero/` should show `lab-reader.md` and `lab-reviewer.md`. If it doesn't, run `bash update.sh` again. From this release on, one run is enough (see the first item below).

- **`update.sh` now finishes in one run, even when a release adds something new.** A running updater worked from the list of machinery paths it started with, so a path added upstream arrived only on your *next* run. Now, if the updater itself changed during the run, it restarts the new copy once, with your original arguments, and that pass picks up anything new. It restarts at most once (a guard variable stops any loop), never in `--check` mode, and in a project's `update.sh` the second pass doesn't repeat the "uncommitted changes will be overwritten" warning for files the first pass just wrote. Tested on bash 5; not yet exercised on bash 3.2 (the macOS default). If the restart ever stops early there, running `bash update.sh` once more completes the update.

- **Two read-only helper agents ship with the engine (Claude Code).** `lab-reader` (Sonnet) answers a question from the files with a short cited answer and marks anything it couldn't confirm, with where it looked. `lab-reviewer` (Opus) runs an adversarial pass — risk, feasibility, scope, or a diff — and reports every finding with severity, confidence and `file:line`, leaving the ranking to you. Both can only read, search and list files. Each one's description says when to use it and that it is not for re-checking your own work. They live in `.claude/agents/lab-zero/`, which is the only part of `.claude/agents/` the updater touches — agents you write yourself stay yours, and `contribute.sh` never sends anything under `.claude/agents/` or `template/.claude/agents/` upstream. **Codex:** these are Claude Code agent files, and Codex doesn't read them — the helpers change nothing for Codex. (The skill changes below do reach Codex.) **If a helper is ever renamed or withdrawn,** that release's notes will carry the `git rm` line, because updating never deletes.

- **Reviews now report everything, then filter.** `/audit` and `/discover-skills` used to cap how many findings they reported (about 8 per file and about 6 candidates per pass). Current models can follow a cap like that literally and report less, not just show less. Now they inventory everything first, then show a ranked short view, and the written report lists every item left out of that view with a one-line reason. An unverifiable `/audit` item goes under **Unverified leads** with where it looked, and is never acted on until a fresh pass verifies it. `/discover-skills` records overflow as `DEFERRED`, so the next sweep looks at it again instead of treating it as settled. A "nothing found" result now names what was checked. `/lab-plan`'s reviewers report every finding too, and the consolidation step lists each one it drops, with the reason.

- **`/lab-plan` no longer asks projects to guard a "shipped engine".** Its list of changes that need a plan was written for the Lab Zero factory. It now reads: code or config others depend on (a published package, a deployed service, a shipped template), a hook, security or auth, user data, a release, or a change spanning several files or systems. It also points at your project constitution as `AGENTS.md` / `CLAUDE.md`, and `/audit` no longer names a Claude-specific tool.

- **A new project's memory starts with the starter habits only.** `new-project.sh` used to copy your Lab's whole memory into each project it graduated — Lab-only memories and facts frozen on the day of stamping included. It now seeds exactly the curated `memory-seed/` starter set, and never overwrites a file that's already there. To also copy your Lab's own memories, pass `--seed-from-lab` (same no-overwrite rule; your Lab's `MEMORY.md` index is not copied over the starter one, so those extra files won't be listed in it). `--no-seed` still skips seeding. `/new-project` now describes this, and correctly says the purpose goes into the project's `AGENTS.md`. **On an existing install:** this affects projects you graduate from now on; existing projects' memory is untouched.

## v1.19.1 — 2026-09-02

**Template cleanup — nothing changes for existing projects.**

The project template's "What this is" section carried a leftover instruction telling you to
write a purpose paragraph that `new-project.sh` had already filled in from your `/kickoff`
answer. Removed.

- **New projects only.** `AGENTS.md` is part of your personal layer, so `update.sh` never
  overwrites it — existing workspaces are unaffected and need no action.
- No machinery, script, or hook changed. Constitution-drift baselines are byte-identical, so
  no existing project gains a drift warning.

## v1.19.0 — 2026-09-01

- **Your tracking files now warn you when an entry is growing into a document.** Two advisory checks join the pre-commit hook. The first reads the rows a commit **newly adds** to `Log/TASKS.md` and names any over **200 bytes** — TASKS is a dashboard, and a row that has become a paragraph belongs in `Sessions/`, `Log/plans/` or `DECISIONS.md` instead. The second reads **wholly-new `## D-` entries** in `Log/DECISIONS.md` and names any over **8 KB**. Both are **warn-only and never block**: existing rows and existing entries are never flagged, so neither can turn your backlog into recurring noise, and editing a line inside an entry you already wrote stays silent. Thresholds are `LAB_ROW_LEN_WARN` (default 200) and `LAB_ENTRY_SIZE_WARN_KB` (default 8). Lengths are counted in **bytes under `LC_ALL=C`**, so an em-dash costs 3 — deliberate, because awk implementations disagree about what a "character" is, and a threshold that moves between machines is worse than one that is slightly strict. The whole block is wrapped so a failure inside it **cannot** stop your commit: the worst case is that the advisory silently does not run, and the shipped suite proves it by deliberately breaking the check and asserting the commit still succeeds. **On an existing install:** `update.sh` delivers both, no config change needed. **Two limits worth knowing:** the checks live in `scripts/`, so they reach every project that updates — but the one-line note in `Log/TASKS.md` that documents the row rule is part of your own `Log/`, which no updater ever touches, so it reaches only projects you graduate from now on. And a Lab home that keeps no `Log/TASKS.md` or `Log/DECISIONS.md` — `~/.Lab` itself, by default — is never covered by either check, permanently.

- **Bug fix: the 128 KB tracking-file block could silently skip on a large commit.** v1.13.0 added a hard block for a tracking file staged over 128 KB, alongside its 64 KB warning tier. Both were fed by a shell pipe that exits at the first match — on a commit staging enough files, the writing side of that pipe was killed before it finished, and the failure was read as "no tracking file staged", so **neither tier ran**. The bigger the commit, the more likely it was to slip. Both tiers, and the new checks, now read their input without a pipe at all. No threshold and no message changed; the gate simply runs when it should. **On an existing install:** `update.sh` delivers the fix.

## v1.18.0 — 2026-09-01

- **`/wrap` now ends by telling you, in plain words, what just happened — and `/bro` can offer itself.** A wrap used to end on a checklist: what was committed, what was reindexed, what the tracking files now say. Accurate, and hard to read when you're tired. `/wrap` gains a final step: three or four short sentences, no headers, no bullets, no file paths or version numbers unless a number is the point — the same register `/bro` writes in. Two guards are hard. The closer is written **only after** the checks above it have passed, so it can never announce an action that didn't fire; and **every real caveat survives into it** — dropping one to make the closer land cleanly is the single failure that step must not produce. It also may not invent scope: no "and next session we'll…". It never replaces the checklist, it follows it. Separately, `/bro` is now **model-invocable**: your agent can reach for it on its own when an answer clearly didn't land, instead of waiting for you to type `/bro`. That also fixes a dead trigger — the skill has always advertised *"or says the last answer was too dense"*, which was inoperative until now. The other ceremonies keep their manual-only flag; this is `/bro` alone. **On an existing install:** `update.sh` delivers both, no config change needed.

- **Your project can now tell you when its `AGENTS.md` has drifted behind the engine.** `update.sh` deliberately never touches `AGENTS.md` or `CLAUDE.md` — they're your constitution, and a whole-file refresh would destroy your own sections. Correct, but it leaves a gap: engine wording that lives *inside* those files can never reach you, so it goes stale silently and stays that way. Every commit now runs a short advisory check that reads a baseline shipped with the release and names any engine line no longer present in your constitution — `[constitution] ⚠️  AGENTS.md carries engine prose that is out of date:`, followed by each expected line. **It is advisory and stays that way:** it never edits a file, never reaches the network, and never blocks a commit — the shipped hook calls it so that even a broken copy of it cannot stop you committing. **Two limits worth knowing:** it runs on every commit, not only when you touch a constitution, because staleness is a property of a file nobody is editing; and it has no memory, so if you reworded a line on purpose it will keep naming that line — ignore it. If the baseline is missing or unreadable it prints nothing at all rather than guessing. **On an existing install:** `update.sh` delivers both the check and its baselines under `scripts/`.

- **A project you graduate no longer gets a hardcoded list of its own skills.** The `AGENTS.md` and `CLAUDE.md` written into a new project used to name every ceremony inline. That list could only ever be right on the day it was stamped — and because `update.sh` never rewrites those two files, it could never be corrected afterwards. It's gone; both now point at the skills directory itself as the always-current list. This is the fix for a real failure: `/bro` shipped in an earlier release and was left undocumented in four of five existing projects, with no mechanism that could have caught up. **On an existing install:** nothing changes — this is the project template, so it reaches projects you graduate from now on. Your own `AGENTS.md` is yours and is never overwritten; if it still names your skills one by one, that list is now yours to maintain or to delete.

- **One caveat about the starter memories.** This release also reworded one shipped starter memory — the one about what wrapping a session means — so it no longer reads as forbidding that new plain-language closer. **It will not reach you if your Lab is already set up.** Starter memories are copied into a fresh Lab home once, per filename, and an existing file is never overwritten, so any Lab that has already been seeded keeps the old wording permanently and has to edit it by hand. Graduated projects never receive the starter memories at all and are unaffected.

## v1.17.0 — 2026-08-31

- **Projects you graduate can now update their own engine.** Until now a stamped project got the engine once, at stamp time, and never again: every drift meant a hand migration, and there was no way to even tell which engine version a project was on. Every project stamped from v1.17.0 ships its own `update.sh` plus an `.agents/VERSION` stamp. Run `bash update.sh --check` **inside the project** to see its engine version against the latest release plus what's new, and `bash update.sh` to refresh the machinery — `scripts/`, `tests/`, the skills, the hooks, `bootstrap.sh`. Your project's own layer is never touched: `Source/`, `AGENTS.md`/`CLAUDE.md`, `identity/`, `Log/`, `Sessions/`, `recall.config.json` and `.claude/settings.json` are yours. (`.claude/settings.json` is excluded deliberately — it holds your project's absolute path from stamp time, and refreshing it would restore the raw placeholder and silently disable every hook.) It pulls the same published releases your Lab does, adds no git remote and writes no local tag, so your project's own release tags are left alone; set `LAB_ZERO_UPSTREAM` if you work from a fork. **Projects stamped before v1.17.0** can install the updater with one line, run inside the project: `git fetch -q https://github.com/cyb213/Lab-Zero.git refs/tags/v1.17.0 && git archive FETCH_HEAD template/update.sh | tar -x --strip-components=1` — then `bash update.sh` brings the rest, including the version stamp. **Two limits worth knowing:** updating adds and overwrites but **never deletes**, so a skill removed upstream leaves a stale copy behind (your `check-skills-sync.sh` pre-commit gate flags the skills case); and template *content* under your own directories — `Log/plans/TEMPLATE.md`, the `Source/` skeletons — never refreshes, because those directories belong to your project. **Not included:** re-pulling identity. Your `identity/IDENTITY.md` is a vendored copy and stays a hand copy. **On an existing install:** `update.sh` delivers the new template to your Lab, so projects you graduate from then on carry the updater; projects graduated earlier need the one-line install above.

## v1.16.0 — 2026-08-15

- **New `/bro` — ask for that last answer again, in plain words.** When a reply lands too dense, too jargon-heavy or too long, `/bro` re-explains **the agent's own previous message** — that is the whole job. It never answers a new question, never adds information that wasn't already there, and never reaches for a tool. Two guards are hard: every path, command, flag, number, version and name survives **exactly** as written (a "simpler" answer that rounds a version is a wrong answer), and every real caveat survives — dropping one to sound cleaner is the single failure it must not produce. It also flattens structure (headers gone, tables become plain sentences), replies in the language of the message it's re-explaining, and defaults to a casual voice unless your `IDENTITY.md` declares a different register. If the agent now thinks the original answer was wrong, it says so instead of re-explaining a mistake more confidently. In Claude Code type `/bro`; on Codex there's no slash dispatcher, so just ask ("say that again, simpler"). Derived from the MIT-licensed [bro-skill](https://github.com/luchasarie/bro-skill) by Hermes Agent + Luka — rewritten for Lab Zero, with the upstream notice inside the skill file. **On an existing install:** `update.sh` delivers it, no config change needed; projects you graduated *before* this release don't get it retroactively.

## v1.15.0 — 2026-08-15

- **Agents now answer you in plain, adaptive language.** Both shipped constitutions — the root `AGENTS.md` and the `template/AGENTS.md` that graduates into a new project — gain a short block: match the depth to the technical level you declared in `IDENTITY.md`, lead with the answer, explain or avoid jargon, keep sentences to one idea, and give one step per sentence when you have to act. The mechanics are borrowed from **ASD-STE100 (Simplified Technical English)** — short sentences, active voice, one name per thing — without its controlled dictionary. Two deliberate limits: it **never** trades exactness for simplicity (paths, commands, flags and versions stay verbatim, and a real caveat is never dropped to sound cleaner), and it doesn't touch code, tables, quoted output, or files the agent writes. Your own stated preferences still outrank it. This is guidance in the always-loaded constitution, not an enforced check. **On an existing install:** `update.sh` refreshes `template/AGENTS.md` for you, but your root `AGENTS.md` is yours — it's never overwritten, so copy the block across by hand if you want it there too.

## v1.14.0 — 2026-08-05

- **The `/lab-plan` planning ceremony now scales to the change instead of firing fixed.** It used to trigger on a file-count ("more than ~2 files") and always run exactly 3 adversarial reviewer passes. Now it triggers on *what the change touches* — a fixed checklist (the shipped engine, a skill/template, a hook, recall, security, or a public release, plus genuinely wide multi-file features) — and treats 3 reviewers as a **ceiling, not a floor**: a change that trips the checklist still gets the full pass, but a small self-contained change can run fewer reviewers (or none), with the risk lens never the one dropped. If you don't use `/lab-plan`, nothing changes for you.

## v1.13.0 — 2026-07-12

- **Oversized tracking files now block a commit (the 64 KB size warning gained a hard 128 KB tier).** v1.12.0 added a warn-only notice when a staged tracking file (`Log/STATUS.md` / `TASKS.md` / `PLAN.md` / `DECISIONS.md`) passed 64 KB — and said it *never blocks a commit*. This adds a second, blocking tier: a tracking file staged over **128 KB** now fails the pre-commit hook (whole-file readability is load-bearing — a file that big has stopped being reliably readable in one pass). The 64 KB warn level (`LAB_TRACKING_SIZE_WARN_KB`) is unchanged; the new block level is `LAB_TRACKING_SIZE_BLOCK_KB` (default 128, and it can never be set below the warn level). To land an oversized tracking file anyway, bypass the hook with `git commit --no-verify`. This only fires once a single tracking file crosses 128 KB, so if yours are a normal size nothing changes.

## v1.12.0 — 2026-07-12

Bug-fix + hardening release — five engine fixes found by a full factory audit, all shipped test-first.

- **Fixed: recall-trail corruption.** A search with no ID hits could write malformed JSON lines into `memory/recall-trail.jsonl`; the trail now always appends exactly one valid line per search. `lab doctor` gains `trail:jsonl` / `misses:jsonl` validity rows, so if an older trail already carries corrupt lines you'll see a plain `WARN N/M unparseable` instead of silent rot.
- **Fixed: harness wiring broke on quotes in the workspace path.** `scripts/wire-harness.sh` now JSON-escapes the workspace root, so a `"` or `\` in your path no longer produces invalid `settings.json` / `hooks.json`.
- **Fixed: `setup-engine.sh` crash under `set -u`** when the extra-args array is empty (bash-3.2-safe guard; behavior otherwise unchanged).
- **Pre-commit hook hardening.** The drift gate now follows renames (`git mv`), reads *staged* content instead of the working tree (an untracked or unstaged edit can no longer satisfy — or slip past — the gate), and adds a warn-only tracking-file size warning at 64 KB (`LAB_TRACKING_SIZE_WARN_KB`; it never blocks a commit).
- **`/wrap` gains a "reconcile superseded claims" duty** — a session that ships work now also corrects any older "not started / not done" claims about it in the tracking files. Plus docs cleanup: kickoff points at `IDENTITY.md` (not a stale filename), `/lab-plan` wording is harness-neutral, seed docs name the genome trio and the `.agents/skills/` ceremony directory, and drift-prone count literals were removed.

## v1.11.2 — 2026-07-09

- **Fixed: graduating a project whose name or one-line purpose contained an apostrophe could break the new workspace and abort the graduation partway through.** `new-project.sh` filled in your `--name`/`--purpose` text across *every* stamped file — including a shell script — by raw find-and-replace, so a value like `O'Brien` or `it's` produced a syntactically broken git pre-commit hook, the initial commit failed, and the new workspace was left half-created. The stamper now substitutes your text only into Markdown, wires the JSON hooks safely, and never rewrites shell files; it also builds the virtualenv and seeds memory *after* the first commit so a failed stamp leaves less behind. Only creating a *new* project was affected — existing workspaces are unchanged.

## v1.11.1 — 2026-06-22

- **Docs: the README and AGENTS now list all the work ceremonies.** `/review-corrections` and `/discover-skills` ship in every Lab and stamped project but were missing from the ceremony lists in the docs — only the core `/lab-plan`, `/audit`, `/wrap` were named. They're now listed alongside the rest (Lab `README` / `AGENTS` / `CLAUDE` + the stamped-project template). Docs only; nothing changes if you just run your Lab.

## v1.11.0 — 2026-06-22

- **New `/discover-skills` — surface the repeatable work worth formalizing.** A ceremony that scans your workspace's own narrative (session-note titles, commit subjects, the planning/decisions logs) for work you keep doing by hand, and writes a single **read-only** review doc proposing which patterns are worth turning into a skill or script — each with a recommendation (codify / document / skip). It **proposes only**: it scaffolds nothing and changes nothing; you decide what to act on (via `/lab-plan`). A low-frequency session-start reminder points you at it once you've built up enough history, stays quiet otherwise, yields to other nudges, and is tunable/silenceable via `LAB_DISCOVER_MIN_SESSIONS` / `LAB_DISCOVER_EVERY`.

## v1.10.1 — 2026-06-21

- **New `CONTRIBUTING.md`.** A short guide on how to report bugs (open an issue) and send machinery changes upstream (`contribute.sh`) — and why you shouldn't PR this repo directly (it's a build output, overwritten each release). Docs only; nothing changes if you just run your Lab.

## v1.10.0 — 2026-06-21

- **First-run setup now shows the embedding-model download instead of looking frozen.** On a fresh clone, the very first index build downloads a ~100MB embedding model — which used to happen in silence, so setup looked hung for a minute or two. Setup now prints a one-time heads-up and lets the live download progress bar through, so you can see it working. Only the first-run bootstrap is affected; later runs are cached, and the manual `recall.sh reindex` command already showed progress.

## v1.9.1 — 2026-06-20

- **Fix: `update.sh` now delivers `PERMISSIONS.md` to existing installs.** v1.9.0 added the `PERMISSIONS.md` guide and a pointer to it from your README, but `update.sh`'s copy-list didn't include the file itself — so updating to v1.9.0 refreshed the pointer without landing the file it points to (a dangling link). This adds `PERMISSIONS.md` to the copy-list, so updating now lands it. Fresh clones already had the file, so nothing changes for them.

## v1.9.0 — 2026-06-20

- **New `PERMISSIONS.md`.** A hand-mapping guide for choosing equivalent permission/approval postures across Claude Code and Codex. It maps Claude's fine-grained `permissions {allow, ask, deny}` + modes to Codex's `approval_policy` + `sandbox_mode`, and notes what's lossy in each direction. It's a map, not an auto-translator: **Lab Zero sets no permissions for you** — safe, prompt-first defaults lead, and riskier postures are described rather than shipped as copy-paste config. Pointers added from README and AGENTS. (Only relevant if you run both harnesses and want to match a posture across them; otherwise nothing changes for you.)

## v1.8.0 — 2026-06-19

- **`lab doctor` — one command to check your install is healthy.** A new read-only `bash scripts/lab-doctor.sh` inspects the whole recall engine in a single pass — virtualenv, dependencies, config, the search index, the embedding model, index freshness, and the Codex hook wiring — and prints a plain OK / WARN / FAIL report with a one-line fix for anything that's off. It exits non-zero only when something is genuinely broken (so you can wire it into your own scripts), does no network call, and changes nothing. Until now these problems only surfaced reactively and cryptically — a failed search, a silent fallback to a degraded state; now you can ask the question directly and get a straight answer. (The Codex check confirms the hook *wiring* and reminds you to run `/hooks` — it doesn't claim the trust step is done, since that's interactive.)

## v1.7.0 — 2026-06-18

- **Hardened leak protection.** A defense-in-depth redaction screen now runs in the pre-commit hook (in addition to the release-time audit), catching accidental personal-data, secret, or absolute-path leaks in staged `src/`/`assets/` changes before they're committed. Mostly relevant if you maintain machinery under those paths; otherwise nothing changes for you.

## v1.6.0 — 2026-06-18

- **The agent learns from your corrections.** When you correct the agent — telling it it got something wrong, or stating a standing preference — those moments are now captured as candidates instead of slipping away. A new `/review-corrections` skill walks you through the pending ones so you can promote the worthwhile lessons into the agent's long-term memory, drop the noise, and flag the rest. It closes the loop, so a correction you make once actually sticks.
- **`recall.sh misses`.** Lists the correction candidates waiting for review (add `--json` for the raw entries), so you can see what's pending before you sit down to triage.
- **A gentle review nudge.** Every so often (about every 8 sessions, tunable) the session-start message reminds you to run `/review-corrections` — but only when there are actually candidates waiting. No network call, instant, works offline.
- **Self-trimming recall logs.** The recall activity logs now keep just their most recent entries (a generous tail, tunable) instead of growing without bound, so a long-lived workspace stays tidy on its own.

## v1.5.0 — 2026-06-18

- **Recall won't silently return bad results after a model change.** If you change the embedding model in your recall config without rebuilding the index, your stored vectors and your new query end up measured with different models — which aren't comparable, and used to produce quiet, low-quality results. Recall now detects the mismatch, refuses with a clear message instead of guessing, and points you at `reindex`. A plain reindex also notices the change on its own and rebuilds the index automatically, so the fix is one command. If you never change the model, nothing changes for you.

## v1.4.0 — 2026-06-18

- **Hybrid recall: exact-token search alongside meaning.** Recall now runs a lexical full-text search next to the existing meaning-based search and fuses the two rankings, so queries for exact tokens — flag names, file paths, env-var names, version tags, library names, error codes — land on the right result even when meaning-based search alone drifts past them. Natural-language search is unchanged: meaning stays the primary signal, the lexical match is a precision booster on top.
- **One-time index upgrade.** The first reindex after this update adds the new lexical index to your existing recall database. `update.sh` runs it for you.

## v1.3.0 — 2026-06-17

- **Sharper recall.** Recall now splits your documents along their heading structure instead of blind fixed-size windows, so a search lands on the right section more often — especially for answers that live in short, deeply-nested sections.
- **Heading breadcrumbs in results.** Each result now shows the full heading path it came from (e.g. `Architecture › Storage › Indexing`), so you can see a match's context at a glance instead of guessing where it sits.
- **One-time index upgrade.** The first reindex after this update rebuilds the recall index with the new structure — a full re-embed, so it's slower than usual just that once. `update.sh` runs it for you.

## v1.2.0 — 2026-06-17

- **Update notifications.** Every so often (about every 12 sessions, tunable) the session-start nudge reminds you to check whether a newer Lab Zero is out. It does no network call itself, so it's instant and works offline — it just reminds you to run the check.
- **`update.sh --check`.** A read-only command that tells you the version you're on, the latest published version, and the changelog for what's new — without changing anything. Run it, decide, then `bash update.sh` if you want it.
- **Tag-aware `update.sh`.** Updates now land the latest *published release*, not whatever happens to be on the main branch at the moment. `--ref <tag|branch>` pins a specific version (or pulls the bleeding edge) on demand.
- **Version awareness.** Every clone now carries a `VERSION` file and this `CHANGELOG.md`, so it can tell what it's running and what's changed.

## v1.1.0 — 2026-06-17

- **`contribute.sh`.** A helper for sending machinery improvements you made locally back upstream: it extracts a machinery-only patch of your changes, runs a fail-closed leak audit over it, and writes a reviewable patch plus a per-path routing table. The mirror image of `update.sh` (which pulls changes down).

## v1.0.1 — 2026-06-16

- **`/new-project --harness`.** The graduation skill now surfaces the harness option, so you can spin up a new project with the Codex layer wired in from the start (not just Claude Code).

## v1.0.0 — 2026-06-15

- **Initial public release.** A clone-and-go agent workspace with:
  - **Recall** — semantic search over your workspace docs plus the agent's long-term memory.
  - **Seeded memory** — a starter set of work-habit lessons the agent follows, extensible as you go.
  - **Continuity** — STATUS + session notes so any session picks up cold.
  - **Ceremonies** — `/setup`, `/kickoff`, `/new-project`, `/lab-plan`, `/audit`, `/wrap`.
  - **File protection** — a best-effort hook that guards sensitive files from structured edits.
- **Harness-agnostic.** Works on Claude Code out of the box; Codex is also supported with a one-time trust step.
- **`update.sh`.** Refresh the machinery (recall engine, template, skills) from upstream without touching your personal layer (identity, memories, projects).
