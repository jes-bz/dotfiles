#!/data/data/com.termux/files/usr/bin/bash
# Black, cursorless screen that keeps Termux in the foreground, where Android
# schedules the host on its faster cores. Any key restores the terminal.

trap 'printf "\033[?25h\033[0m"; clear' EXIT
printf '\033[0m\033[2J\033[H\033[?25l'
read -rsn1
