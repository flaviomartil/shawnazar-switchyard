#!/bin/sh
# Fails if any workflow uses a runner that is not GitHub-hosted.
# This repository is public: a fork PR must never run on a self-hosted runner.
# Allowed: ubuntu-*, macos-*, windows-*. Expressions are refused so every label stays reviewable.
set -eu
status=0
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -e "$f" ] || continue
  grep -n 'runs-on:' "$f" | while IFS= read -r line; do
    value=$(printf '%s' "$line" | sed -E 's/^[0-9]+:[[:space:]]*runs-on:[[:space:]]*//; s/[[:space:]]*#.*$//; s/^["'\'']//; s/["'\'']$//')
    case "$value" in
      ubuntu-*|macos-*|windows-*) ;;
      *) echo "$f:${line%%:*}: runner '$value' is not an allowed GitHub-hosted label" >&2; echo fail ;;
    esac
  done
done | grep -q fail && status=1
if [ "$status" -ne 0 ]; then
  echo "Only GitHub-hosted runners (ubuntu-*, macos-*, windows-*) are allowed." >&2
fi
exit "$status"
