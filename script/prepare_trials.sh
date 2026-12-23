#!/bin/sh
# From the repository root, pass the absolute path of a newly built installer.
set -eu
installer=${1:?Pass an absolute path to the installer}
case "$installer" in /*) ;; *) echo "Expected an absolute installer path" >&2; exit 1;; esac
run=$(mktemp -d "${TMPDIR:-/tmp}/obligated-trials.XXXXXXXX")
mkdir "$run/empty" "$run/existing" "$run/regenerated"
cp -R test/fixtures/shipping/. "$run/existing/"
for project in empty existing; do
  (cd "$run/$project" && sh "$installer" >&2)
done
(cd "$run/existing" && python3 -B -m unittest -v >&2)
cp -R "$run/existing/contract" "$run/existing/.agents" "$run/regenerated/"
(cd "$run" && find empty existing regenerated -type f | LC_ALL=C sort > inputs.txt)
printf '%s\n' "$run"
