
#!/usr/bin/env bash

# HNY 2027
# ZAKKTH-AI

set -u

[[ -t 1 ]] || {
    echo "Interactive terminal required."
    exit 1
}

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
}

trap cleanup EXIT
trap 'exit 0' INT TERM

printf '\033[?25l'

colors=("$GOLD" "$RED" "$CYAN" "$PINK" "$GREEN" "$WHITE")
symbols=("*" "+" "." "✦" "·" "✧")

frame=0

while true; do
    cols=$(tput cols)
    rows=$(tput lines)

    (( cols < 10 || rows < 8 )) && {
        sleep 1
        continue
    }

    center_x=$((cols / 2))
    center_y=$((rows / 2))

    printf '\033[2J\033[H'

    # Starry background
    for ((i=0; i<cols*rows/35; i++)); do
        x=$((RANDOM % cols + 1))
        y=$((RANDOM % rows + 1))
        c=${colors[RANDOM % ${#colors[@]}]}
        s=${symbols[RANDOM % ${#symbols[@]}]}

        printf '\033[%d;%dH%b%s%b' "$y" "$x" "$c" "$s" "$RESET"
    done

    # Header
    title="HAPPY NEW YEAR"
    title_x=$((center_x - ${#title}/2))

    printf '\033[%d;%dH%b%b%s%b' \
        "$((center_y - 4))" "$((title_x > 0 ? title_x : 1))" \
        "$BOLD" "$GOLD" "$title" "$RESET"

    # Moving 2027: right to left
    year="2027"
    year_y=$center_y
    year_x=$((cols - (frame % (cols + 4))))

    case $((frame / 3 % 4)) in
        0) year_color=$GOLD ;;
        1) year_color=$PINK ;;
        2) year_color=$CYAN ;;
        3) year_color=$WHITE ;;
    esac

    if (( year_x >= 1 )); then
        printf '\033[%d;%dH%b%b%s%b' \
            "$year_y" "$year_x" "$BOLD" "$year_color" "$year" "$RESET"
    elif (( year_x > -3 )); then
        offset=$((-year_x + 1))
        printf '\033[%d;1H%b%b%s%b' \
            "$year_y" "$BOLD" "$year_color" \
            "${year:offset}" "$RESET"
    fi

    # Footer
    greeting="Wishing you a wonderful year!"
    greeting_x=$((center_x - ${#greeting}/2))

    printf '\033[%d;%dH%b%s%b' \
        "$((center_y + 4))" "$((greeting_x > 0 ? greeting_x : 1))" \
        "$CYAN" "$greeting" "$RESET"

    footer="ZAKKTH-AI presents"
    footer_x=$((center_x - ${#footer}/2))

    printf '\033[%d;%dH%b%s%b' \
        "$((rows - 1))" "$((footer_x > 0 ? footer_x : 1))" \
        "$PINK" "$footer" "$RESET"

    frame=$((frame + 1))
    sleep 0.08
done
