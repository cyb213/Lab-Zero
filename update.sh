#!/usr/bin/env bash
# update.sh — refresh the Lab MACHINERY from upstream (Lab-Zero) without touching
# your PERSONAL layer. Lands the latest PUBLISHED version (git tag), not a
# mid-flight branch HEAD.
#
#   Usage:
#     bash update.sh                 # update machinery to the latest published version
#     bash update.sh --check         # read-only: your version vs latest + what's new
#     bash update.sh --ref <tag|br>  # update to a specific tag (e.g. v1.1.0) or branch
#     bash update.sh --help
#
#   Machinery (refreshed from upstream): the recall + file-protection engine
#       (scripts/, .claude/hooks/), ALL shipped work-ceremony skills in BOTH the
#       canonical .agents/skills/ and the committed .claude/skills/ copies, the
#       shipped subagent lanes in .claude/agents/lab-zero/ (that subdirectory ONLY),
#       the project template/, the engine tests/, new-project.sh, bootstrap.sh,
#       update.sh, contribute.sh, README.md, PERMISSIONS.md, CHANGELOG.md, VERSION, LICENSE,
#       .env.example, the memory-seed/, and — merged in, never clobbered — the
#       .gitignore leak-control lines.
#   Personal (left alone): IDENTITY.md, AGENTS.md, CLAUDE.md, recall.config.json,
#       .claude/settings.json, your own .claude/agents/* (anything outside lab-zero/),
#       .env, Projects-REGISTRY.md, Log/, Sessions/, and your agent memory namespace. AGENTS.md / CLAUDE.md are your constitution — yours
#       to edit; diff them against upstream by hand if you want engine-side wording
#       updates (see the footer).
#
# Don't hand-edit machinery files — they get overwritten here. Customize via the
# personal layer (IDENTITY / AGENTS / CLAUDE) instead.
#
# Versioning — `update.sh` lands the latest PUBLISHED tag (e.g. v1.2.0), not whatever
# is on upstream's main branch right now. `--check` shows what you're on vs the latest
# plus the changelog; `--ref` pins a specific version (or a branch, to pull the
# bleeding edge). If upstream has no tags, it falls back to the branch HEAD.
#
# Limitation — `git checkout` ADDS and UPDATES paths but NEVER DELETES. A skill or
# hook that was renamed/removed upstream leaves a stale local copy (an "orphan");
# update.sh will not auto-remove it (deleting a path under your tree is unsafe). The
# known live case: a pre-2A Lab still carries the old `.claude/skills/plan` (the
# planning skill was renamed /plan -> /lab-plan). After the first update that orphan
# sits with no `.agents/skills/plan` sibling, which the skills-sync gate flags — so
# clean it by hand: `git rm -r .claude/skills/plan` (see the footer).
#
# One run is enough — update.sh is itself machinery, so this run may replace the very
# file it is executing. When it does, the run re-executes the NEW copy once (same
# arguments, LAB_ZERO_UPDATE_REEXEC=1 so it can't loop) right after the MACHINERY loop.
# That second pass picks up any path the new copy added to MACHINERY — before this, a
# new path landed only on your SECOND run. An update.sh older than this still needs
# two runs the one time it updates itself to this version.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"
UPSTREAM_URL="${LAB_ZERO_UPSTREAM:-https://github.com/cyb213/Lab-Zero.git}"

# ── self-update bookkeeping (captured FIRST, before anything can change) ───────
# The MACHINERY loop below may replace this very file (update.sh is machinery). So
# capture now, while the file on disk IS the copy that is running: the original
# arguments (the parse loop below shifts them away) and a checksum of this file. After
# the loop, a different checksum means the loop just installed a new update.sh — see
# the re-exec step there. LAB_ZERO_UPDATE_REEXEC and the LAB_ZERO_UPDATE_PASS1_* vars are
# internal: only that step sets them.
SELF="$ROOT/$(basename "${BASH_SOURCE[0]}")"
ORIG_ARGS=("$@")
self_sum() { if [[ -f "$SELF" ]]; then cksum < "$SELF"; fi; }
SELF_SUM="$(self_sum)"

# ── args (parse BEFORE any network; --help works even outside a git repo) ──────
MODE=update          # update | check
REF=""               # explicit --ref override (a tag like v1.1.0, or a branch)
usage() {
  cat <<'EOF'
update.sh — refresh Lab machinery from upstream (Lab-Zero), to the latest published version.

  bash update.sh                 update machinery to the latest published version (git tag)
  bash update.sh --check         read-only: show your version vs latest + what's new
  bash update.sh --ref <tag|br>  update to a specific tag (e.g. v1.1.0) or a branch
  bash update.sh --help          this help

Refreshes only MACHINERY; your personal layer (identity, memories, projects) is left
alone. See the header of this file for the full machinery/personal split.
EOF
}
while [[ $# -gt 0 ]]; do
  case "$1" in
    --check)   MODE=check ;;
    --ref)     shift; REF="${1:-}"
               [[ -n "$REF" ]] || { echo "[update] ERROR: --ref needs a value (a tag like v1.1.0, or a branch)." >&2; exit 2; } ;;
    --ref=*)   REF="${1#*=}"
               [[ -n "$REF" ]] || { echo "[update] ERROR: --ref needs a value (a tag like v1.1.0, or a branch)." >&2; exit 2; } ;;
    -h|--help) usage; exit 0 ;;
    -*)        echo "[update] ERROR: unknown flag '$1' (try --check, --ref <tag|branch>, --help)." >&2; exit 2 ;;
    *)         echo "[update] ERROR: unexpected argument '$1'." >&2; exit 2 ;;
  esac
  shift
done

git rev-parse --git-dir >/dev/null 2>&1 || {
  echo "[update] ERROR: not a git repo. Re-clone from $UPSTREAM_URL to enable updates." >&2; exit 1; }

# Highest vX.Y.Z tag from a ref/tag list on stdin (strips refs/tags/ + ^{} peels).
latest_semver() { sed -e 's#.*refs/tags/##' -e 's/\^{}$//' | grep -E '^v[0-9]' | sort -V | uniq | tail -1; }

# ── --check : read-only current-vs-latest + changelog ──────────────────────────
# Makes NO changes to your files, machinery, or git history. The version compare is a
# pure `git ls-remote` read against the URL (no remote-add, no ref write) — so the
# common "you're current" path writes literally nothing. Only when behind does it
# fetch the new tag's objects (read-only network) to show the changelog.
if [[ "$MODE" == "check" ]]; then
  CURRENT=""
  [[ -f "$ROOT/VERSION" ]] && CURRENT="$(head -1 "$ROOT/VERSION" | tr -d '[:space:]')"
  CURRENT="${CURRENT:-unknown}"

  latest="$(git ls-remote --tags "$UPSTREAM_URL" 'refs/tags/v*' 2>/dev/null | latest_semver || true)"
  if [[ -z "$latest" ]]; then
    echo "[update] Could not reach upstream, or it has no published versions."
    echo "[update]   upstream:  $UPSTREAM_URL"
    echo "[update]   you're on: $CURRENT"
    exit 0
  fi

  # behind? "unknown" (pre-versioning) is always treated as behind.
  newest="$(printf '%s\n%s\n' "$CURRENT" "$latest" | sort -V | tail -1)"
  if   [[ "$CURRENT" == "unknown" ]]; then behind=1
  elif [[ "$CURRENT" == "$latest"  ]]; then behind=0
  elif [[ "$newest"  == "$latest"  ]]; then behind=1
  else behind=0   # local is AHEAD of the latest tag (e.g. a dev build)
  fi

  if [[ "$behind" -eq 0 ]]; then
    echo "[update] ✅ You're on the latest Lab Zero ($latest). Nothing to update."
    exit 0
  fi

  # Behind → fetch ONLY the new tag's objects (no remote-add, no local ref written)
  # and read the changelog from it.
  git fetch -q "$UPSTREAM_URL" "refs/tags/$latest" 2>/dev/null || true
  changelog="$(git show "FETCH_HEAD:CHANGELOG.md" 2>/dev/null || true)"

  if [[ "$CURRENT" == "unknown" ]]; then
    echo "[update] You're on:  unknown (pre-versioning — older than $latest)"
  else
    echo "[update] You're on:  $CURRENT"
  fi
  echo "[update] Latest:      $latest"
  echo
  if [[ -n "$changelog" ]]; then
    echo "What's new:"
    echo
    # Two-branch extractor (never dumps the whole file):
    #  - CURRENT is a header present in the changelog ⇒ print the sections NEWER than it
    #    (top `## vX` down to, but excluding, the CURRENT header);
    #  - CURRENT is "unknown" or not found ⇒ print ONLY the top section.
    if [[ "$CURRENT" != "unknown" ]] && grep -qE "^## $CURRENT([[:space:]]|$)" <<<"$changelog"; then
      section="$(awk -v cur="$CURRENT" '
        /^## v/ { started=1 }
        started && $0 ~ "^## " cur "([ \t]|$)" { exit }
        started { print }
      ' <<<"$changelog")"
    else
      section=""
    fi
    # Fallback (and the unknown/not-found case): top section only.
    [[ -n "$section" ]] || section="$(awk '/^## v/ { c++; if (c==2) exit } c>=1 { print }' <<<"$changelog")"
    printf '%s\n' "$section"
    echo
  else
    echo "[update] (changelog unavailable at $latest — see the GitHub releases page)"
    echo
  fi
  echo "[update] To update, run:  bash update.sh"
  exit 0
fi

# ── update mode ────────────────────────────────────────────────────────────────
had_error=0

# ── pass-2 handover (see the one-run self-update step below) ────────────────────
# The re-exec'd second pass reuses the FIRST pass's resolved commit instead of asking
# upstream again: no race with a tag published in between, and no second network call
# that could fail after pass 1 already rewrote machinery (a partial update). Trusted only
# when every check holds — the re-exec guard is set, the PID matches (exec keeps it, so a
# value leaked from a shell can't), the commit is a full hex SHA that exists locally, and
# the warning count is a plain number (it reaches arithmetic). Otherwise: resolve as
# usual. The handover vars are internal and are unset right after reading.
handover=0
if [[ -n "${LAB_ZERO_UPDATE_REEXEC:-}" && "${LAB_ZERO_UPDATE_PASS1_PID:-}" == "$$" ]] \
   && [[ "${LAB_ZERO_UPDATE_PASS1_SRC:-}" =~ ^[0-9a-f]{40}([0-9a-f]{24})?$ ]] \
   && git cat-file -e "${LAB_ZERO_UPDATE_PASS1_SRC}^{commit}" 2>/dev/null; then
  handover=1
  SRC="$LAB_ZERO_UPDATE_PASS1_SRC"
  REF="${LAB_ZERO_UPDATE_PASS1_REF:-$SRC}"
  if [[ "${LAB_ZERO_UPDATE_PASS1_WARN:-}" =~ ^[0-9]+$ ]]; then had_error=$((10#$LAB_ZERO_UPDATE_PASS1_WARN)); fi
  echo "[update] continuing from the first pass: $REF"
fi
unset LAB_ZERO_UPDATE_PASS1_REF LAB_ZERO_UPDATE_PASS1_SRC LAB_ZERO_UPDATE_PASS1_WARN LAB_ZERO_UPDATE_PASS1_PID

if [[ "$handover" -eq 0 ]]; then
# ensure an 'upstream' remote points at Lab-Zero
if ! git remote get-url upstream >/dev/null 2>&1; then
  git remote add upstream "$UPSTREAM_URL"
  echo "[update] added remote upstream -> $UPSTREAM_URL"
fi
git fetch -q upstream
# Belt-and-suspenders: explicitly fetch version tags (the plain fetch already
# auto-follows annotated tags reachable from main; this makes it explicit). On
# failure, WARN + bump had_error and fall back to branch HEAD below — never a silent
# HEAD update behind a green banner (D-022 discipline).
if ! git fetch -q upstream 'refs/tags/v*:refs/tags/v*' 2>/dev/null; then
  echo "[update]   WARN: could not fetch version tags from upstream." >&2
  had_error=$((had_error+1))
fi
BR="$(git remote show upstream 2>/dev/null | sed -n 's/.*HEAD branch: //p')"; BR="${BR:-main}"

# Resolve the ref to update FROM (validated BEFORE the MACHINERY loop so a typo'd
# --ref fails fast instead of WARNing on every path behind a confusing half-update):
#   --ref override → the latest published tag → (no tags) the branch HEAD.
if [[ -n "$REF" ]]; then
  if   git rev-parse --verify -q "refs/tags/$REF^{commit}" >/dev/null 2>&1; then
    :                                  # an exact tag (e.g. v1.1.0)
  elif git rev-parse --verify -q "upstream/$REF^{commit}" >/dev/null 2>&1; then
    REF="upstream/$REF"                # a branch on upstream (pull its HEAD)
  elif git rev-parse --verify -q "$REF^{commit}" >/dev/null 2>&1; then
    :                                  # a raw commit / otherwise-resolvable ref
  else
    echo "[update] ERROR: --ref '$REF' does not resolve to a tag or branch on upstream." >&2
    exit 2
  fi
  echo "[update] updating to pinned ref: $REF"
else
  latest_tag="$(git tag -l 'v*' | sort -V | tail -1 || true)"
  if [[ -n "$latest_tag" ]]; then
    REF="$latest_tag"
    echo "[update] latest published version: $REF"
  else
    REF="upstream/$BR"
    echo "[update] no version tags upstream — using branch HEAD ($REF)."
  fi
fi
# Pin the exact commit now. $REF stays the display name (and the user-copyable hints);
# every read below uses $SRC, and the re-exec hands $SRC to the second pass.
SRC="$(git rev-parse --verify "$REF^{commit}")"
fi
pre_loop_warn="$had_error"

# machinery paths (the ONLY things refreshed). Whole DIRECTORIES wherever possible so
# a future skill / hook is picked up automatically — no more hand-listing each one
# (the bug this rewrite fixes). git checkout adds/updates but NEVER deletes, so a
# renamed/removed path leaves an orphan (see the header + footer).
#
# Renaming or withdrawing a shipped lane (a file under .claude/agents/lab-zero/) or any
# other machinery file therefore leaves the old copy behind — and an orphaned lane keeps
# loading in every session. The release that renames/withdraws one MUST put the exact
# `git rm <old path>` line in its CHANGELOG entry (which `update.sh --check` shows);
# this script will never delete it for you.
MACHINERY=(
  scripts                 # recall engine, wire-harness, setup-engine, check-skills-sync, git-hooks
  template                # the project genome stamped by new-project.sh
  tests                   # engine tests
  new-project.sh
  bootstrap.sh
  update.sh
  contribute.sh           # the up-path helper (sibling of this down-path script)
  README.md
  PERMISSIONS.md          # consumer-facing posture map; README links to it (must travel together)
  CHANGELOG.md            # user-facing changelog (what `update.sh --check` reads)
  VERSION                 # release-stamped version line (so a clone knows what it runs)
  LICENSE
  .env.example            # engine env template (your live .env stays personal)
  memory-seed
  .agents/skills          # canonical ceremonies — ALL shipped skills (one dir per skill; whole-dir checkout)
  .claude/skills          # committed Claude Code copies — ALL shipped skills
  .claude/hooks           # file-protection + any Claude hook scripts (recall hooks live under scripts/)
  .claude/agents/lab-zero # shipped subagent lanes — the SUBDIR only; your own .claude/agents/* stay yours
)

# The loop AND the re-exec step sit in ONE { … } group on purpose. bash reads a script
# incrementally, and the loop can replace this file. git checkout writes a fresh file,
# so bash keeps reading the old one — but a group is parsed whole before any of it runs,
# so the code that decides whether to re-exec is already in memory however the file got
# replaced. If update.sh did not change, reading on past the group is safe (same bytes).
{
echo "[update] refreshing machinery from $REF…"
for p in "${MACHINERY[@]}"; do
  if git checkout "$SRC" -- "$p" 2>/dev/null; then
    echo "[update]   refreshed $p"
  else
    echo "[update]   WARN: could not refresh $p (not in upstream tree?)" >&2
    had_error=$((had_error+1))
  fi
done

# ── one-run self-update: re-exec the NEW update.sh once ────────────────────────
# If the loop just replaced this file, the new copy may name MACHINERY paths this old
# copy doesn't know about. Hand over to it now, once:
#   • same arguments;
#   • LAB_ZERO_UPDATE_REEXEC=1, so the new copy never re-execs again (no loop);
#   • LAB_ZERO_UPDATE_PASS1_{REF,SRC,WARN,PID} = this pass's display ref, resolved commit,
#     pre-loop warning count and PID, so the new copy reuses this exact commit with no
#     second fetch (see the pass-2 handover above). A copy older than the handover
#     ignores them and resolves again;
#   • --check never gets here (it exits read-only above).
# What this first pass deliberately leaves to the second: the .gitignore merge, the
# deps/reindex and the footer. The second pass redoes the whole MACHINERY loop — every
# path above plus any new one, from the same commit — so its summary and warning count are
# the authoritative ones. This pass's WARN lines stay on screen above the hand-off line,
# which repeats their count, so nothing from here is hidden. A hard failure in this pass
# (set -e) exits before this point with its own non-zero status; after `exec`, the
# second pass's exit status is the run's exit status.
# If update.sh is missing or unchanged, nothing happens here and this pass finishes.
if [[ -z "${LAB_ZERO_UPDATE_REEXEC:-}" ]]; then
  new_sum="$(self_sum)"
  if [[ -n "$new_sum" && "$new_sum" != "$SELF_SUM" ]]; then
    echo "[update] update.sh itself changed — re-running the new copy once to finish"
    echo "[update]   (this first pass: $had_error warning(s); the second pass redoes every path)"
    echo
    LAB_ZERO_UPDATE_REEXEC=1 LAB_ZERO_UPDATE_PASS1_REF="$REF" LAB_ZERO_UPDATE_PASS1_SRC="$SRC" \
    LAB_ZERO_UPDATE_PASS1_WARN="$pre_loop_warn" LAB_ZERO_UPDATE_PASS1_PID="$$" \
      exec "${BASH:-bash}" "$SELF" ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"}
  fi
fi
}

# .gitignore — APPEND-IF-MISSING, never whole-replace. A plain `git checkout` would
# overwrite the file and silently drop any ignore lines you added (itself a leak
# vector). Instead read upstream's via `git show` and append only the lines you don't
# already have — this delivers the Codex leak-control lines (.codex/,
# AGENTS.override.md, .lab/) with ZERO clobber of your own.
if up_gitignore="$(git show "$SRC:.gitignore" 2>/dev/null)"; then
  touch "$ROOT/.gitignore"
  gi_added=0
  while IFS= read -r line; do
    if [[ -z "$line" ]]; then continue; fi
    if ! grep -qxF -- "$line" "$ROOT/.gitignore"; then
      printf '%s\n' "$line" >> "$ROOT/.gitignore"
      gi_added=$((gi_added+1))
    fi
  done <<< "$up_gitignore"
  if [[ "$gi_added" -gt 0 ]]; then
    echo "[update]   .gitignore: appended $gi_added new line(s) (append-only — never removes yours)"
  else
    echo "[update]   .gitignore: already current"
  fi
else
  echo "[update]   WARN: could not read upstream .gitignore" >&2
  had_error=$((had_error+1))
fi

# ── recall: refresh deps + reindex ONLY WHEN NEEDED (best-effort; never fails the update) ──
# The indexer heals itself on a schema or model-name change (scripts/recall-index.py), so
# the default is an incremental reindex. A full rebuild (--force) only when one of these
# holds — the cases the self-heal can't see:
#   • a previous full rebuild did not finish: --force wipes the index before re-embedding,
#     so an interrupted run leaves it partial; the marker below survives Ctrl-C / a crash;
#   • the indexer code changed in this update (or isn't committed yet): `git status
#     --porcelain` sees staged, unstaged AND untracked changes vs your last commit;
#   • the pip upgrade changed the installed fastembed version (same model name, possibly
#     different vectors).
# Progress: the indexer's own stdout lines are relayed, indented; stderr passes straight
# through (download bars, errors). A failed reindex is one WARN with the rerun command —
# it is not counted in the machinery warning total, because the machinery did refresh.
RECALL_MARKER="$ROOT/.lab/reindex-force-pending"
fe_ver() { "$ROOT/.venv/bin/python" -c 'import importlib.metadata as m; print(m.version("fastembed"))' 2>/dev/null || echo none; }
relay() { local l; while IFS= read -r l || [[ -n "$l" ]]; do printf '[update]     %s\n' "$l"; done; }
if [[ ! -x "$ROOT/.venv/bin/python" ]]; then
  echo "[update] recall: not set up here (no .venv) — skipping the reindex"
else
  fe_before="$(fe_ver)"
  if [[ -x "$ROOT/.venv/bin/pip" ]]; then
    "$ROOT/.venv/bin/pip" install -q --upgrade sqlite-vec fastembed 2>/dev/null || true
  fi
  fe_after="$(fe_ver)"
  reasons=""
  if [[ -e "$RECALL_MARKER" ]]; then
    reasons="a previous full rebuild did not finish"
  fi
  if ! git rev-parse --verify -q HEAD >/dev/null 2>&1 \
     || [[ -n "$(git status --porcelain -- scripts/recall-index.py scripts/recall_lib.py 2>/dev/null)" ]]; then
    reasons="${reasons:+$reasons; }indexer code changed in this update"
  fi
  if [[ "$fe_before" != "$fe_after" ]]; then
    reasons="${reasons:+$reasons; }fastembed $fe_before → $fe_after"
  fi
  if [[ -z "$reasons" ]]; then
    echo "[update] recall: updating the index (changed files only)"
    if bash scripts/recall.sh reindex | relay; then ri_ok=1; else ri_ok=0; fi
  else
    echo "[update] recall: full rebuild ($reasons) — this can take many minutes; progress below"
    { mkdir -p "$ROOT/.lab" && : > "$RECALL_MARKER"; } 2>/dev/null || true
    if bash scripts/recall.sh reindex --force | relay; then ri_ok=1; rm -f "$RECALL_MARKER"; else ri_ok=0; fi
  fi
  if [[ "$ri_ok" -eq 0 ]]; then
    echo "[update]   WARN: recall reindex failed — your index may be incomplete. Rerun by hand: bash scripts/recall.sh reindex --force" >&2
  fi
fi

echo
if [[ "$had_error" -eq 0 ]]; then
  echo "[update] ✅ machinery refreshed to $REF; your personal layer was left untouched."
else
  echo "[update] ⚠️  machinery refreshed WITH $had_error warning(s) — some paths could NOT be"
  echo "[update]     updated (see the WARN lines above). Your engine may be half-updated;"
  echo "[update]     resolve those before relying on it."
fi
echo "[update]    Review:  git diff --staged"
echo "[update]    Commit:  git commit -m 'update lab machinery'"
echo
echo "[update] Personal files are NOT auto-updated. CLAUDE.md, AGENTS.md and"
echo "[update] recall.config.json are yours; if you want upstream's wording, diff by hand:"
echo "[update]    git diff HEAD $REF -- AGENTS.md CLAUDE.md recall.config.json"
# The /plan -> /lab-plan rename hint: only while the pre-2A orphan dir is still there.
if [[ -d "$ROOT/.claude/skills/plan" ]]; then
  echo "[update] One rename to apply by hand on a pre-2A Lab: the planning skill was"
  echo "[update] renamed /plan -> /lab-plan. Update any '/plan' mention in your"
  echo "[update] AGENTS.md / CLAUDE.md, and remove the stale orphan dir:"
  echo "[update]    git rm -r .claude/skills/plan"
fi
# Codex re-wire hint (D-111): the generated .codex/ layer (hooks, identity override,
# helper agents) is git-ignored and never refreshed here. Print the exact re-wire line
# only when .lab/harnesses names codex — exact-line matches only, so a stray line can't
# reach the command; absolute + shell-quoted path; the recorded set, so a claude,codex
# workspace isn't narrowed to codex-only.
lz_harness() { grep -qx "$1" "$ROOT/.lab/harnesses" 2>/dev/null; }
if lz_harness codex; then
  lz_set="codex"; lz_harness claude && lz_set="claude,codex"
  echo "[update] Codex: the generated .codex/ layer (hooks + helper agents) is git-ignored"
  echo "[update] and does NOT refresh here. Re-wire it (wiring only, no reinstall):"
  echo "[update]    LAB_BOOTSTRAP_SKIP_ENGINE=1 bash $(printf %q "$ROOT/bootstrap.sh") --harness $lz_set"
fi
