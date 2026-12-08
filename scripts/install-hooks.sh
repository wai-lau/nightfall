#!/usr/bin/env bash
# (Re)install version-controlled git hooks as symlinks into the repo's hooks dir.
# Manages pre-commit (lint + line length) and pre-push (public-leak-check).
# graphify owns post-commit/post-checkout (reinstall those with: graphify hook
# install). An existing hook that is not one of ours is left alone, with a note.
set -e

cd "$(git rev-parse --show-toplevel)"
# A linked worktree shares the main checkout's hooks dir: a link from there into
# the worktree's scripts/ would die with the worktree and take every hook along.
if [ "$(cd "$(git rev-parse --git-dir)" && pwd)" != \
     "$(cd "$(git rev-parse --git-common-dir)" && pwd)" ]; then
  echo "install-hooks: run this from the main checkout, not from a linked worktree." >&2
  exit 1
fi
hooks="$(git rev-parse --git-path hooks)"
mkdir -p "$hooks"
for h in pre-commit pre-push; do
  chmod +x "scripts/$h"
  if [ -e "$hooks/$h" ] && [ ! -L "$hooks/$h" ]; then
    echo "NOTE: $hooks/$h exists and is not a symlink: left alone. Chain scripts/$h from it."
    continue
  fi
  ln -sf "$PWD/scripts/$h" "$hooks/$h"
  echo "$h hook installed (-> scripts/$h)."
done
