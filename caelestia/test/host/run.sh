#!/usr/bin/env bash
# Живой хост Caelestia отдельным процессом. Оболочке нужны модули omarchy-shell (qs.Commons, qs.Ui): рядом с shell.qml
# кладём ссылки на них во временном каталоге. Каталог печатается первой строкой — он нужен для IPC:
#   quickshell -p <каталог> ipc call caelestia dashboard
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d -t cae-host.XXXXXX)
for m in /usr/share/omarchy/shell/*/; do ln -s "${m%/}" "$tmp/"; done
cp "$here/shell.qml" "$tmp/shell.qml"
echo "$tmp"
export CAE_SHELL=${CAE_SHELL:-$(cd "$here/../.." && pwd)/shell}
exec env -u QT_SCALE_FACTOR quickshell -p "$tmp"
