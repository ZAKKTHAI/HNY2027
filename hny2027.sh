
#!/usr/bin/env bash

# HNY 2027 - ZAKKTH-AI
# Terminal New Year Animation

set -u

[[ -t 1 ]] || {
    echo "Interactive terminal required."
    exit 1
}

RESET='\033[0m'
BOLD='\033[1m'
GOLD='\033[38;5;220m'
CYAN='\033[38;5;51m'
PINK='\033[38;5;213m'
GREEN='\033[38;5;82m'
WHITE='\033[97m'
DIM='\033[38;5;244m'

cleanup() {
    printf '\033[0m\033[?25h\033[2J\033[H'
}

trap cleanup EXIT
trap 'exit 0' INT TERM

printf '\033[?25l'

# Large 5x7 lettering
declare -a GLYPH

get_glyph() {
    case "$1" in
        0)
            GLYPH=(
                "█████"
                "█   █"
                "█   █"
                "█   █"
                "█   █"
                "█   █"
                "█████"
            )
            ;;
        2)
            GLYPH=(
                "█████"
                "    █"
                "    █"
                "█████"
                "█    "
                "█    "
                "█████"
            )
            ;;
        7)
            GLYPH=(
                "█████"
                "    █"
                "   █ "
                "  █  "
                " █   "
                " █   "
                " █   "
            )
            ;;
    esac
}

# Render one row of 2027
make_year_line() {
    local row=$1
    local digit
    local result=""

    for digit in 2 0 2 7; do
        get_glyph "$digit"
        result+="${GLYPH[$row]}  "
    done

    YEAR_LINE="${result%  }"
}

# Draw horizontally scrolling text with clipping
draw_scrolling_line() {
    local line=$1
    local y=$2
    local x=$3
    local width=$4

    local length=${#line}
    local offset=0
    local visible_width=$length
    local start=$x

    if (( x > width || x + length < 1 )); then
        return
    fi

    if (( x < 1 )); then
        offset=$((1 - x))
        visible_width=$((length - offset))
        start=1
    fi

    if (( start + visible_width - 1 > width )); then
        visible_width=$((width - start + 1))
    fi

    (( visible_width > 0 )) || return

    local visible="${line:offset:visible_width}"

    printf '\033[%d;%dH%b%b%s%b' \
        "$y" "$start" "$BOLD" "$GOLD" "$visible" "$RESET"
}

colors=("$GOLD" "$CYAN" "$PINK" "$GREEN" "$WHITE")
symbols=("*" "+" "." "✦" "·" "✧")

frame=0
year_width=26

while true; do
    cols=$(tput cols)
    rows=$(tput lines)

    if (( cols < 30 || rows < 16 )); then
        printf '\033[2J\033[H'
        echo "Please enlarge your terminal (minimum 30x16)."
        sleep 1
        continue
    fi

    center_x=$((cols / 2))
    center_y=$((rows / 2))

    printf '\033[2J\033[H'

    # Starry background
    for ((i=0; i<cols*rows/40; i++)); do
        x=$((RANDOM % cols + 1))
        y=$((RANDOM % rows + 1))

        c=${colors[RANDOM % ${#colors[@]}]}
        s=${symbols[RANDOM % ${#symbols[@]}]}

        printf '\033[%d;%dH%b%s%b' "$y" "$x" "$DIM" "$s" "$RESET"
    done

    # Header
    title="HAPPY NEW YEAR"
    title_x=$((center_x - ${#title}/2))

    printf '\033[%d;%dH%b%b%s%b' \
        "$((center_y - 6))" "$title_x" \
        "$BOLD" "$PINK" "$title" "$RESET"

    # Large scrolling 2027
    year_x=$((cols - (frame % (cols + year_width))))

    for ((r=0; r<7; r++)); do
        make_year_line "$r"
        draw_scrolling_line \
            "$YEAR_LINE" \
            "$((center_y - 3 + r))" \
            "$year_x" \
            "$cols"
    done

    # Greeting
    greeting="Wishing you a wonderful year!"
    greeting_x=$((center_x - ${#greeting}/2))

    printf '\033[%d;%dH%b%s%b' \
        "$((center_y + 5))" "$greeting_x" \
        "$CYAN" "$greeting" "$RESET"

    # Footer
    footer="ZAKKTH-AI presents"
    footer_x=$((center_x - ${#footer}/2))

    printf '\033[%d;%dH%b%s%b' \
        "$((rows - 2))" "$footer_x" \
        "$PINK" "$footer" "$RESET"

    # Exit hint
    printf '\033[%d;%dH%b%s%b' \
        "$rows" "$((cols - 12))" "$DIM" "Q: Exit" "$RESET"

    frame=$((frame + 1))

    # Non-blocking keyboard input
    key=""
    read -rsn1 -t 0.08 key || true

    case "$key" in
        q|Q)
            break
            ;;
    esac
done

exit 0
