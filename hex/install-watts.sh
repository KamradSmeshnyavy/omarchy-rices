#!/usr/bin/env bash
# Ватты в рентгене окон: разрешает группе power читать счётчики энергии процессора Intel (RAPL).
#   ./install-watts.sh           включить (сейчас и после каждой загрузки)
#   ./install-watts.sh --undo    вернуть как было: только root
# Почему это не включено сразу: по точным показаниям энергии программа теоретически может подсматривать за вычислениями
# других программ (атака PLATYPUS), поэтому ядро и закрыло счётчики. Доступ получает группа power, а не все.
set -euo pipefail
rule=/etc/tmpfiles.d/hex-watts.conf
if [[ ${1:-} == --undo ]]; then
  sudo rm -f "$rule"
  for f in /sys/class/powercap/intel-rapl:*/energy_uj; do sudo chown root:root "$f"; sudo chmod 0400 "$f"; done
  echo "Счётчики снова читает только root."
  exit
fi
id -nG "$USER" | tr ' ' '\n' | grep -qx power || { echo "Пользователь не в группе power: sudo usermod -aG power $USER, затем войти заново." >&2; exit 1; }
printf '%s\n' '# HEX: ватты в рентгене окон (rices/hex/install-watts.sh)' 'z /sys/class/powercap/intel-rapl:*/energy_uj 0440 root power - -' | sudo tee "$rule" >/dev/null
sudo systemd-tmpfiles --create "$rule"
cat /sys/class/powercap/intel-rapl:0/energy_uj >/dev/null && echo "Готово: в рентгене (Super+Alt+X) появится строка pwr."
