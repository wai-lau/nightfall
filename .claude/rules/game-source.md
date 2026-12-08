---
paths:
  - "nightfall-src/**"
---

# Game source conventions (non-obvious)

Loaded when a file under `nightfall-src/` is read or edited. Design and
component map: `ARCHITECTURE.md`.

**Programs** (`nightfall-src/programs/*.ts`, `IProgram`): `actions[].run(ac,
tc, selfID, targetID)` returns an array of `ac.*` effect promises, all
awaited. `targetID` is the program id at the targeted cell, or **null** for
empty space: gate effects on it (Kuang-12/13 Devour only `growTarget(self)`
when `targetID` is set, so it grows only on a real hit). Variant pairs
(Kuang-12 enemy / Kuang-13 player, LogicBomb / LogicBomb2) share stats and
behaviour and the `id` differs. LogicBomb / LogicBomb2 also differ in art
(`color` / `iconImageFile`); Kuang-12 / Kuang-13 are identical in art too
(both the `emet` sprite, `rgb(48,48,51)` dark grey, the emet icon's tile
background): the captured-same-program merge. Program icons follow tile
background == `color`; emet's slate tile sets it.

**program.list ordering** (`components/uploadEntries.ts`): programs group by
line (`PROGRAM_CATEGORIES`; a line the player owns fewer than two distinct
programs of, and any uncategorized program, falls into the trailing
`everything-else` group), and groups render in that order. Within a group the
order is by **warez tier** (which warez node sells it, lowest-left). A program
sold at no warez node (the starter Clog.01) carries forward the preceding line
member's tier, so starters lead and upgrade variants trail their base;
tie-break by canonical line index. `buildUploadEntries` is the single source
of truth shared by render and keyboard nav (`Battle.keyboardUploadIndex`, init
**-1** = nothing highlighted; the first nav clamps to row 0).

**Audio unlock** (`components/AudioPlayer.tsx`): all game audio is Web Audio
(`new AudioContext()`), which iOS mutes under the Ring/Silent switch and
starts suspended. `unlockAudio()` runs on the first user gesture (a one-shot
`pointerdown`/`touchend`/`keydown` listener in `componentDidMount`): it
resumes the context, fires a 1-sample blip, and loops `audio/silence.wav`
through an `HTMLMediaElement` so the page's audio session becomes "playback",
which the switch does NOT mute, so audio plays in silent mode and Do Not
Disturb. It mirrors the /hosaka TTS page in exec-fn.

**Move undo** (`components/Battle.tsx`, `undoStates`): a per-program map of
full-state snapshots. One is taken the first time a program is selected while
still pristine (`movesRemaining === numMoves && !hasActed`, in
`componentDidUpdate`) and never overwritten by re-selection, so `undo()`
reverts ALL of that program's moves this turn; `undo()` restores a fresh
clone and keeps the snapshot for repeat undos. The program's snapshot is
deleted when it acts (`createOnAct`) and all are cleared at `nextTurn`: never
undo past an attack or across a turn.

**Tutorial** (`components/Tutorial.tsx` + `index.css`): blocks input with a
window-capture click/keydown listener (no overlay). Only clicks whose path
includes the highlighted `.tutorial-target`, the `.dialogue-buttons`, or the
exec-fn wrapper's `#wai-fs-btn` (fullscreen) pass through; game keys are
blocked except the current stage's allowed keys. `body.tutorial-active`
suppresses the white selected-unit outline flash on every unit, so the only
flashing outline is the tutorial ring (`tutorial-pulse`, 0.16s, Superphreak
yellow `#f5d71e`, `index.css`). The state is toggled by the
`body.tutorial-active` class.

**Recolour rule:** recolouring a program means updating BOTH its `.ts`
`color` AND its icon PNG (`nightfall-src/bin/recolor_icons.py`).

**Netmap:** only `Netmap3D.tsx` is rendered (the old 2D `Netmap.tsx` is gone;
do not recreate it).

**Pronouns:** match canon character pronouns (Superphreak stays ungendered).
