# nightfall ｡◕‿◕｡

Browser RPG. Hack corporations, fight databattles, unravel the net.
Live at **[wai-lau.net/nightfall](https://wai-lau.net/nightfall)**.

---

## Deploy ＼(＾O＾)／

This repo lives at `/exec-fn/nightfall-incident/` **on the production server**,
volume-mounted into exec-fn at `/app/nightfall/` (it is a git submodule of exec-fn). FastAPI serves `static/` from
the volume, so building writes the live files — no ssh / scp / push-pull.

```bash
cd /exec-fn/nightfall-incident/nightfall-src
NODE_ENV=production npm run build   # webpack → ../static/ (live); ~45s
```

`npm run build` sets `NODE_ENV=production` itself. A bare `webpack` call without it builds
the wrong asset paths, and the game loads to a black screen.
`static/js/`, `static/css/` and `static/media/` are gitignored — building IS the deploy; commit the
source separately. No container restart needed.

### Verify

```bash
# 302 to /guest?next=/nightfall = healthy (the page is guest-gated)
curl -s -o /dev/null -H 'Accept: text/html' \
  -w '%{http_code} %{redirect_url}\n' https://wai-lau.net/nightfall
# the time of the build that is live
curl -sfI https://wai-lau.net/nightfall-game/static/js/bundle.js \
  | grep -i last-modified
```

---

## Stack (╯°□°）╯

| Thing | What |
|-------|------|
| TypeScript + React | UI + game logic |
| Webpack | Bundle → `../static/` |
| FastAPI (exec-fn) | Builds the `/nightfall` page (guest-gated); serves assets as a static mount |
| Docker volume | `./nightfall-incident → /app/nightfall` |
