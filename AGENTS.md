# AGENTS.md — your Lab

> Your home base for thinking through ideas, analysis, and building your projects. This is the **canonical, harness-agnostic** constitution for this workspace — loaded by whichever coding agent you use (via this file directly, or via the `CLAUDE.md` wrapper for Claude Code). (This is the genericized "Lab Zero" architecture — clone it, make it yours.)

## What this is
The **Lab** is where you ideate and analyze, then **graduate** serious ideas into their own full-rig project workspaces under `~/Projects/<slug>/`. The Lab and each project are separate git repos with separate memory namespaces, so work in one never collides with another.

Capabilities available in every session here:
- **Recall** — semantic search over your docs + the agent's long-term memory.
- **Seeded memory** — a starter set of work-habit lessons the agent follows (extend it as you go).
- **Continuity** — STATUS + session notes so any session picks up cold.
- **Skills** — `/setup` (personalize), `/kickoff` (shape a raw idea), `/new-project` (graduate it), plus the full set of ceremonies shipped in `.agents/skills/` — one directory per skill; each `SKILL.md`'s frontmatter says when to use it (that directory is the always-current list).

## Who you're working with
Your identity + working style live in `@IDENTITY.md` (imported below). Fill it in via `/setup` or by hand. Everything the agent should know about *you* goes there, not here.

@IDENTITY.md

## How to work here
- **First run (fresh clone):** if there's no `.venv/` yet, the workspace isn't bootstrapped — run `bash bootstrap.sh` first (sets up the recall engine, wires the hooks, seeds memory). Then, if `IDENTITY.md` still has `<…>` placeholders, run `/setup`. If the user just says "set this up," do both, in that order.
- **New idea:** `/kickoff` to shape it into a clear brief (the agent interviews you one question at a time, and reads any existing code the idea touches as ground truth). When it's shaped, `/new-project` graduates it into `~/Projects/<slug>/`.
- **Continuing project work:** do it *inside* the project workspace (`cd ~/Projects/<slug>`), which has its own context, recall, and tracking. Keep the Lab for ideation and cross-project thinking.
- **Permissions (Claude Code + Codex):** Lab Zero ships no permission overrides, so each harness keeps its own defaults, and the two differ. [PERMISSIONS.md](PERMISSIONS.md) says what each does out of the box and how to match a posture across them by hand (nothing is auto-translated).

## Working discipline + continuity

<!-- SYNC: keep this block byte-identical in every constitution file that carries it; edit all copies together -->
> **When you're talking to the user, communicate for the reader in front of you.** Match the depth to their declared technical level and preferences in `IDENTITY.md` — more depth or reasoning-first if that's what they asked for. Don't assume expertise they didn't claim, and don't condescend to expertise they did. Lead with the answer, then the detail. Explain or avoid jargon rather than leaving it unexplained. Write short, full sentences, one idea each. Use flowing prose where ideas connect, and bullets for separate items. When the user must act, give one step per sentence. Prefer the active voice when you know who acted. Use one name per thing and don't vary it for style. Stated preferences outrank these habits, but never the rules that follow. Keep paths, commands, filenames, flags, and versions **exact** — never round or "simplify" them. Use each thing's real name for the context you're in. Never drop a real caveat or uncertainty to sound simpler. None of this applies to code, tables, quoted output, or files you write — they stay as dense and complete as the work needs.

- On session start: read [Log/STATUS.md](Log/STATUS.md) + the latest file in `Sessions/`, then resume.
- Write progressive notes to `Sessions/YYYY-MM-DD_NNN_<slug>.md` as you work (numbering starts at 001).
- **One task per session**, then `/wrap`. Don't batch tasks or auto-start the next from a backlog. Exception: a coordinator session the user starts with `/coordinator` runs several tasks, each picked with the user; each worker does one task and the coordinator wraps it.
- **Plan consequential work** — any change to the shipped engine, a skill/template, a hook, recall, security, or a release (a small self-contained change doesn't need it) — with **`/lab-plan`** (up to a 3-reviewer adversarial pass, scaled to the change). **Test-first is required here** where behavior is checkable — write the failing test before the code. Run **`/audit`** when tracking or specs may have drifted from reality.
- The Lab runs **light ceremony** (`Log/STATUS.md` + session notes); graduated projects get the fuller convention (STATUS / TASKS / PLAN / DECISIONS). The full set of ceremonies in `.agents/skills/` is available in both (that directory is the always-current list).

## Recall
`bash scripts/recall.sh "<query>"` — semantic search over this workspace + the agent's seeded memory. `reindex` after material doc changes. `stats` to inspect the index. Config: [recall.config.json](recall.config.json).

## Projects
Graduated projects are listed in [Projects-REGISTRY.md](Projects-REGISTRY.md) — the map of what you've spun up, surfaced at session start.

## Keeping the machinery up to date
This Lab was cloned from `Lab-Zero`. To pull newer machinery (recall engine, template, skills) without touching your personal layer (identity, memories, projects), run `bash update.sh`. See [README.md](README.md).
