---
name: wrap
description: Cleanly wrap a work session — ground state against git+filesystem, update and de-bloat the tracking files, ensure the next-session landing pad is grounded (not invented), scan staged changes for leaked secrets, then commit (and push if there's a remote). Invoke at session end, or whenever the user says "wrap".
---

# Session Wrap Protocol

Wrap is a sequence of **verified mechanical actions, not a written summary.** Writing a tidy "shipped X, next Y" paragraph fires a false *done* signal while the actual actions stay untouched. Do the actions, verify each one fired, **then** report what fired. A written summary may never stand in for the actions. It is allowed only as the Step 9 closer, after every action has fired and been verified.

Run the steps in order. At every step, tracking files are **hypotheses**; `git` + the filesystem are **ground truth**. Never copy a status word ("done"/"shipped"/"deferred") from a tracking row without confirming it against reality first.

## Arguments

`$ARGUMENTS` — optional. A session-number hint (only if parallel sessions make the number genuinely ambiguous) or a one-line wrap note. Default: ground the number yourself in Step 0.

## Step 0 — Ground state

```bash
cd "$(git rev-parse --show-toplevel)"
git branch --show-current          # confirm intended branch
git status --porcelain             # what's actually changed this session
git log --oneline -8               # most recent committed sessions
ls -t Sessions/ | head -4          # most recent session notes
```

- **Session number N:** highest `NNN` across `ls Sessions/` (committed + working tree). If this session already created its note, **reuse that file** — do not mint a new number. If starting the note now, N = highest existing + 1. One session = exactly one note file (continuation work reuses the same file).
- **Parallel-session collision:** another session sharing this tree may have claimed N or the next decision ID. Cross-check `git log --oneline | grep -iE "session [0-9]+"`. If a clash is possible, take the next free number. The pre-commit hook is the mechanical backstop.
- **Clobber check:** if `git status` shows changes you did not make this session, STOP — a parallel session may have edited the tree. Re-read those files; recover via `git stash` if needed. Do not blindly overwrite.

## Step 1 — Verify completion is real

For every task this session claims to have finished: verify it, don't assume it. "I wrote the code" ≠ done. Confirm via the file existing / the test passing / the command succeeding / the deploy landing. If something is only partially done, it is **not** "done" — record it as in-progress.

## Step 2 — Update + ground + de-bloat the tracking files

Update the workspace's tracking files (those listed in `recall.config.json` → `tracking_files`; `Log/STATUS.md` at minimum) so they reflect the **final** state:

- **`Log/STATUS.md`** — current project state.
- **`Log/TASKS.md`** (if used) — live dashboard. Move completed items to "Recently Done" (keep ~10). Update WIP / Next Up.
- **`Log/PLAN.md`** (if used) — mark tasks done; the full historical record.
- **`Log/DECISIONS.md`** (if used) — add an entry for any decision made this session.

**De-bloat as you write:** keep tracking rows terse (≤200 bytes); detail goes to `Sessions/`, `Log/plans/`, or DECISIONS.md — not into the row. If a row has grown into a paragraph, trim it to a pointer. The pre-commit hook warns — never blocks — on rows a commit newly adds to `Log/TASKS.md`, and on wholly-new `## D-` entries over 8 KB in `Log/DECISIONS.md`.

**Reconcile superseded claims:** if this session executed, shipped, or reversed something an earlier entry recorded as pending / "NOT started", update that PLAN/DECISIONS record in place (or append a dated correction) — tracking must state the session outcome, not the pre-session state.

**Drift gate:** every configured tracking file needs the literal `session N` (no zero-padding). Where the pre-commit drift hook is installed, it blocks the session-note commit without it.

## Step 3 — Session note

Ensure `Sessions/YYYY-MM-DD_NNN_<slug>.md` exists. It must carry the final state, not an "I'll come back to this" stub. If the note has a verification block, fill every field (`n/a — <reason>` if it doesn't apply) — the act of filling it IS the spot-check.

## Step 4 — Next-session landing pad (ground it — don't declare it)

Confirm the next session can pick up cleanly: tracking WIP / Next Up rows are **coherent and grounded against reality**, and any in-progress `Log/plans/*.md` has an accurate `Status:` field. That is the whole job here.

**Don't** author new scope, list "next session we should…", or announce what comes next — that presumes the user's priorities. Document state — done / blocked / decisions-needed — and let the user choose the next move. (A user-set reply shape may ask for one recommendation — see Step 9.)

## Step 5 — Redaction scan (before any push)

Mechanical secret-scan over the staged diff. Run **before** push:

```bash
git diff --cached -U0 | grep -nE '^\+' | grep -inE \
  'eyJ[A-Za-z0-9_-]{20,}|sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|AKIA[0-9A-Z]{16}|[0-9]{8,12}:AA[A-Za-z0-9_-]{30,}|(token|secret|api[_-]?key|password|bearer)["'"'"' :=]+[A-Za-z0-9_./+:-]{20,}'
```

If any line matches: **STOP. Do not push.** Surface the `file:line` + matched pattern to the user — they decide redact-only vs. rotate. A false positive (test fixture, public key) is fine to clear after eyeballing, but the scan must run and you must look.

## Step 6 — Reindex recall

If any indexed doc changed materially this session (anything under the `index_globs` in `recall.config.json`, or auto-memory):

```bash
bash scripts/recall.sh reindex     # incremental — only changed files
```

## Step 7 — Commit (+ push if there's a remote)

```bash
git add -A
git commit -m "session N — <one-line: what shipped + decision id if any>"
git remote -v >/dev/null 2>&1 && git push || true
```

The pre-commit drift hook gates the tracking-file `session N` rule and the parallel-session number-collision check. If it blocks, fix the cause — use `--no-verify` only with a real reason (emergency, tooling, backfill), and say so.

## Step 8 — Confirm clean wrap, then report actions

```bash
git status --short                 # must be clean (committed, not just staged)
git log @{u}..HEAD 2>/dev/null     # empty if pushed (or no upstream)
ls -la memory/index.db             # mtime newer than your last doc edit, if you reindexed
```

Only after the checks pass, report the wrap as a list of **actions that fired** (committed SHA, files touched, tests run, decisions logged, reindex done) — not a narrative. If any check fails, do the action first, then report. This step is the list. A narrative belongs only in Step 9. It never replaces this list, and it comes after it unless a user-set shape puts it first (Step 9).

## Step 9 — Close with a plain-language TL;DR (3–4 short sentences)

**If the user's instructions explicitly set a shape for wrap or status replies** (an output style
that names `/wrap`, for example), that shape governs this reply: its order, its sections, and
whether it ends with one recommendation and a question. Under that shape, this closer is its
summary or TL;DR, wherever the shape puts it, and Step 8's list is its status section. The shape
never lifts these: every action Step 8 confirmed (commit, push, reindex, tests) is listed in this
reply, even past the shape's length budget; the reply waits for Step 8's checks; it claims no
action Step 8 did not confirm; and bad news stays in. A recommendation goes in the reply only and
adds no scope to the tracking files.

Unless a user-set shape orders it differently (above), the last thing you output is a **short, plain closer**, written in the `/bro` register. This is a
**durable, required step** — the wrap is not finished without it.

**Do not write the closer until Step 8's checks have passed.** If a check failed, you are not at
Step 9 yet — go do the action.

**Do not invoke the `/bro` skill as a tool.** `/bro` re-explains a *previous* message; here you are
writing fresh. Borrow its register, inlined below so this works whether or not the skill is loaded.

### The rules for this closer

- **3–4 sentences. No headers, no bullets, no tables, no code block.** Just sentences.
- **Plain language.** No decision IDs, no file paths, no SHAs, no jargon, no counts — unless a number
  *is* the point. Those all live above it; this is the part that stands on its own.
- **Casual and direct** — "so basically…", "the short version is…". A touch of personality is the point.
  If `IDENTITY.md` declares a different register, that wins.
- **Say the bad news here too.** If something broke, was left undone, or a claim of ours died, it goes
  in these sentences — not only in the detail above. **Dropping a caveat to make the closer land
  cleanly is the one failure this step must never produce.**
- **It must not restate the beats above it.** If it reads as a summary of the summary, cut it and write
  what actually mattered instead.
- **No new scope.** State what happened and what it means for the reader; never announce
  next-session work. *"And next session we'll…"* is the invention **Step 4** forbids. (A user-set
  shape's recommendation is the one exception — see the top of this step.)
- **Never claim an action fired that Step 8 did not confirm.** The closer inherits Step 8's
  verified list; it adds no outcome of its own.
- **Answer in the language of the conversation.**

### Why this exists

Steps 0-8 **are** the wrap; this is how you hand it over. The closer is earned by the actions above
it and never stands in for them. Someone who reads only these sentences and closes the terminal should have the true picture:
what happened, whether it was good or bad, and what it means for them.

## What `/wrap` does NOT do

- Does **not** invent or announce next-session scope (Step 4), beyond the one recommendation a user-set shape asks for (Step 9).
- Does **not** push if the redaction scan hits (Step 5).
- Does **not** mark anything "done" that wasn't verified (Step 1).
- Does **not** bypass the drift gate to "save time."
- Does **not** skip Step 9, and does **not** let the closer restate the beats above it.

## When to invoke

- the user says "wrap", "wrap it up", "let's close the session", or invokes `/wrap`.
- You judge the session's work is complete and it's time to close.
- After a context-weight warning, once the in-flight task reaches a committable state.
