---
name: build-game
description: >-
  Build the Nightfall game so a source change goes live, and check that it
  did. Use when a change under nightfall-src/ must reach the site, or when the
  game shows a black screen or stale assets after a build.
---

# Build and deploy the game

Building IS the deploy. On the droplet this repo is
`/exec-fn/nightfall-incident`, bind-mounted into the exec-fn container at
`/app/nightfall`, and FastAPI serves `static/` straight from the mount. A
build in a home checkout changes nothing live. Design: `ARCHITECTURE.md`,
"Build and deploy" and "Serving topology".

## Steps (on the droplet)

1. Build, in the background (it takes about 45s):

   ```bash
   cd /exec-fn/nightfall-incident/nightfall-src
   NODE_ENV=production npm run build     # webpack -> ../static/ (live)
   ```

2. Check the live site:

   ```bash
   curl -s -o /dev/null -H 'Accept: text/html' \
     -w '%{http_code} %{redirect_url}\n' https://wai-lau.net/nightfall
   curl -sfI https://wai-lau.net/nightfall-game/static/js/bundle.js \
     | grep -i last-modified
   ```

   Healthy: the first prints `302 https://wai-lau.net/guest?next=/nightfall`
   (the page is guest-gated, so a visitor without a cookie is sent to the
   guest page; a 5xx is a fault), and the second prints the time of the build
   you just ran. To see the page itself, open it in a signed-in browser.

3. Commit the source separately. `static/js/` and `static/css/` are
   gitignored; no container restart is needed.

## Traps

- **A bare `webpack` call needs `NODE_ENV=production`.** Without it the
  compiled asset paths are wrong and the game loads to a silent black screen
  (assets 404). `npm run build` sets the variable itself. Type the prefix
  anyway: exec-fn's `nightfall-build-guard.py` reads the command text and
  denies a build that lacks it, or one not run in the background.
- **`static/media/` is in `.gitignore`, but 112 files in it ARE tracked**
  (committed before the ignore), so a rebuild that renames a hashed asset
  shows as a tracked change. `node_modules/`, save JSONs (`save*.json`,
  `gamesave_*.json`) and `graphify-out/` are properly ignored.
- **No manual cache-bust.** `index.html` loads `./static/css/bundle.css` and
  `./static/js/bundle.js` (not hashed); exec-fn appends `?v=<mtime>` at serve
  time and the save-sync loader adds `v=Date.now()` to the script, so it is
  refetched every load. Lazy per-level chunks are content-hashed.
- **The page is built per request by exec-fn** (`api/routes_nightfall.py`);
  assets come from the `/nightfall-game/` static mount, with an empty tmpfs
  masking `nightfall-src/` inside the container (the host copy is untouched).
