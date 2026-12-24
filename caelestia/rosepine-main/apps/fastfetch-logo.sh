#!/bin/sh
# Логотип Caelestia в fastfetch; зовёт его fastfetch.jsonc темы, рядом лежат fastfetch-logo.kitty и .txt (logo.py).
#   logo     рисунок из текста; в kitty и Ghostty — пустое место под картинку; в узком окне — ничего
#   picture  картинка поверх этого места (первый модуль). Прямо в логотипе нельзя: её данные fastfetch принял бы за
#            текст в тысячи клеток шириной
# В tmux картинок нет, хотя TERM там бывает тот же. Код цвета \033[0m — чтобы ответ не был пустым: на пустой
# логотип fastfetch рисует свой, а пустой модуль пропускает вместе со строкой.
here=$(dirname "$0")
kind=text
case "$TERM$TMUX$ZELLIJ$NVIM" in xterm-kitty | xterm-ghostty) kind=picture ;; esac
cols=$(stty size </dev/tty 2>/dev/null | cut -d' ' -f2)
[ "${cols:-99}" -lt 70 ] && kind=none

case "$1$kind" in
logotext) cat "$here/fastfetch-logo.txt" ;;
logopicture)
  for _ in 1 2 3 4 5 6 7 8 9; do printf '\033[0m%26s\033[0m\n' ''; done ;;
picturepicture)
  printf '\0337\033[2B\033[3G' # отступы логотипа: 2 сверху, 2 слева
  cat "$here/fastfetch-logo.kitty"
  printf '\0338\033[0m' ;;
*) printf '\033[0m\n' ;;
esac
