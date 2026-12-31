
#!/usr/bin/env bash

# HNY 2027 - Happy New Year Terminal Animation
# Copyright (C) 2027 ZAKKTH-AI

set -u

if [[ ! -t 1 ]]; then
    echo "hny2027: interactive terminal required."
    exit 1
fi

# ANSI colors
RESET='\033[0m'
BOLD='\033[1m'
GOLD='\033[38;5;220m'
RED='\033[38;5;196m'
CYAN='\033[38;5;51m'
PINK='\033[38;5;213m'
GREEN='\033[38;5;82m'
WHITE='\033[97m'

cleanup() {
    printf '\033[0m\033[?25h\033[2J\033[H'
    exit 0
}

trap cleanup INT TERM EXIT

printf '\033[?25l\033[2J'

colors=("$GOLD" "$RED" "$CYAN" "$PINK" "$GREEN" "$WHITE")
symbols=("*" "+" "." "✦" "·" "✧")

frame=0

while true; do
    cols=$(tput cols)
    rows=$(tput lines)

    printf '\033[H'

    # Background
    for ((y=0; y<rows; y++)); do
        for ((x=0; x<cols; x++)); do
            if (( RANDOM % 100 < 3 )); then
                c=${colors[RANDOM % ${#colors[@]}]}
                s=${symbols[RANDOM % ${#symbols[@]}]}
                printf '%b%s%b' "$c" "$s" "$RESET"
            else
                printf ' '
            fi
        done
        printf '\n'
    done

    # Center position
    center_x=$((cols / 2))
    center_y=$((rows / 2))

    # Main title
    title="HAPPY NEW YEAR"
    title_x=$((center_x - ${#title} / 2))
    title_y=$((center_y - 4))

    printf '\033[%d;%dH%b%b%s%b' \
        "$title_y" "$title_x" "$BOLD" "$GOLD" "$title" "$RESET"

    # Animated 2027
    case $((frame % 4)) in
        0) year_color=$GOLD ;;
        1) year_color=$PINK ;;
        2) year_color=$CYAN ;;
        3) year_color=$WHITE ;;
    esac

    year="2027"
    year_x=$((center_x - 2))
    year_y=$((center_y - 1))

    printf '\033[%d;%dH%b%b' "$year_y" "$year_x" "$BOLD" "$year_color"
    printf '  ____  _____  ____  ____ \n'
    printf '\033[%d;%dH' "$((year_y + 1))" "$year_x"
    printf ' |___ \|___ / |___ \|___ \\\n'
    printf '\033[%d;%dH' "$((year_y + 2))" "$year_x"
    printf '   __) | |_ \   __) | __) |\n'
    printf '\033[%d;%dH' "$((year_y + 3))" "$year_x"
    printf '  / __/ ___) | / __/ / __/\n'
    printf '\033[%d;%dH' "$((year_y + 4))" "$year_x"
    printf ' |_____|____/ |_____|_____|\n'
    printf '%b' "$RESET"

    # Greeting
    greeting="Wishing you a wonderful year!"
    greeting_x=$((center_x - ${#greeting} / 2))

    printf '\033[%d;%dH%b%s%b' \
        "$((center_y + 6))" "$greeting_x" "$CYAN" "$greeting" "$RESET"

    # Footer
    footer="ZAKKTH-AI presents"
    footer_x=$((center_x - ${#footer} / 2))

    printf '\033[%d;%dH%b%s%b' \
        "$((rows - 2))" "$footer_x" "$PINK" "$footer" "$RESET"

    frame=$((frame + 1))
    sleep 0.25
done
