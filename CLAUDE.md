# nightfall

Standalone browser RPG, served at `wai-lau.net/nightfall` by the exec-fn
container (guest-gated: a Turnstile `guest_session` or the owner login).

- How the game works: **ARCHITECTURE.md**; history: **ARCHAEOLOGY.md**.
- How exec-fn serves it (page route, save slots, bind mount): exec-fn's
  ARCHITECTURE.md §20f and §17e.
- File and symbol map: `graphify-out/` (generated, gitignored; `/graphify`
  rebuilds it). The hand-written layout is in ARCHITECTURE.md.

## Rules

- **A git submodule of exec-fn** (`wai-lau/nightfall`, at
  `nightfall-incident/` since 2026-10-14). Commit here as usual: exec-fn's
  push hook pushes this repo first, then bumps and pushes exec-fn's pointer.
  An exec-fn deploy refuses while this repo holds a commit the parent has not
  recorded.
- **Building is the deploy, and only on the droplet.** There the repo is
  `/exec-fn/nightfall-incident`, bind-mounted into the container at
  `/app/nightfall`; FastAPI serves `static/` from the mount, so a build
  writes the live files (no ssh, scp or push-pull). A home checkout has no
  live mount. Steps, traps and the live check: the `build-game` skill
  (`.claude/skills/build-game/SKILL.md`).
- **Build with `NODE_ENV=production npm run build`, in the background.**
  `npm run build` sets the variable itself; only a bare `webpack` call without
  it gives the silent black screen. The prefix is typed anyway: exec-fn's
  `nightfall-build-guard.py` reads the command text and denies a build that
  lacks it, or one not run in the background.
- **`static/js/` and `static/css/` are gitignored:** only source is tracked.
  Commit the source separately from building.
- **Type-check before pushing a type-touching change:** `npm run typecheck`
  in `nightfall-src/` (about 50s). Neither ESLint (not type-aware) nor the
  build (`transpileOnly`) catches type errors.
- **Editing game source** (`nightfall-src/**`): the conventions in
  `.claude/rules/game-source.md` apply. It loads on those paths when this repo
  is the project; from exec-fn, read it first.
- **Only `Netmap3D.tsx` and `components/netmap3d/` are rendered.** The 2D
  `components/Netmap.tsx` is gone; do not recreate it (exec-fn's
  `dead-file-guard.sh` denies the edit).

## Checks

- **Pre-commit** is this repo's own hook (`scripts/pre-commit`), not exec-fn's
  sub-repo shim: ESLint on staged `nightfall-src/**/*.ts(x)`, stylelint on
  staged `nightfall-src/**/*.css`, then `line-length-check` on staged added
  lines (100 characters, markdown table rows 160). Errors block; warnings
  print and pass. It runs no tests and no type-check.
- **Pre-push** runs `public-leak-check` (owner quotes, logins, named people).
- `bash scripts/install-hooks.sh` installs both on a fresh clone
  (`.git/hooks/` symlinks; the scripts are the source of truth).
- **Post-commit / post-checkout** belong to graphify (`graphify hook
  install`). On the droplet `GRAPHIFY_SKIP_HOOK=1` in the deploy user's
  `~/.zshenv` keeps them inert; `graphify-out/` is rebuilt by hand.
- The Claude Code guard hooks are exec-fn's (`.claude/hooks/` there, every one
  fails open) and fire only for sessions running in exec-fn.

**Docs rule:** this file is an index. Design goes to ARCHITECTURE.md, history
to ARCHAEOLOGY.md, game-source conventions to the path-scoped rule.
