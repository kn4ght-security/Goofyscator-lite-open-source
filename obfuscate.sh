#!/bin/sh
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if command -v lua >/dev/null 2>&1; then
  exec lua "$DIR/goofuscator.lua" "$@"
elif [ -x "$DIR/lua" ]; then
  exec "$DIR/lua" "$DIR/goofuscator.lua" "$@"
else
  echo "Need lua on PATH" >&2
  exit 1
fi
