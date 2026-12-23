#!/usr/bin/env bash
# Компиляция всех QML оболочки без окон. Ей нужны модули omarchy-shell (qs.Commons, qs.Ui): рядом с shell.qml
# кладём ссылки на них во временном каталоге. Выход 1, если что-то не собралось.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
tmp=$(mktemp -d -t cae-compile.XXXXXX)
for m in /usr/share/omarchy/shell/*/; do ln -s "${m%/}" "$tmp/"; done
cp "$here/shell.qml" "$tmp/shell.qml"
export CAE_SHELL=$root/shell
CAE_ROOTS=$(cd "$root/shell" && find . -name '*.qml' -printf '%P ')
export CAE_ROOTS
out=$(env -u QT_SCALE_FACTOR timeout 60 quickshell -p "$tmp" 2>&1 || true)
grep -A3 'CAE-ERR' <<<"$out" || true
grep -o 'CAE-DONE.*' <<<"$out"
grep -q 'CAE-DONE bad=0' <<<"$out"
