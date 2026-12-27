#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/tests"; rmdir "$tmp"' EXIT
clang -Wall -Wextra Source/tests.c -o "$tmp/tests"
"$tmp/tests"
