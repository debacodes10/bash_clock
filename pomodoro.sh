#!/bin/bash

LOG_FILE="$HOME/.pomodoro_history"
MINUTES=25

while getopts "m:" opt; do
    case $opt in
        m) 
            if [[ "$OPTARG" =~ ^[0-9]+$ ]]; then
                MINUTES=$OPTARG
            else
                echo -e "\033[1;31mError: Minutes must be a positive integer.\033[0m"
                echo "Usage: $0 [-m minutes]"
                exit 1
            fi
            ;;
        *) echo "Usage: $0 [-m minutes]"; 
        exit 1 
        ;;
    esac
done

DURATION=$((MINUTES * 60))
TOTAL=$DURATION
ELAPSED=0

START_DATE=$(date +%Y-%m-%d)
START_TIME=$(date +%H:%M:%S)

cleanup() {
    echo -e "\033[?25h"
    echo -e "\nTimer stopped. (Session not logged)"
    exit 0
}
trap cleanup SIGINT SIGTERM

echo -e "\033[?25l"

while [ $DURATION -gt 0 ]; do
    mins=$((DURATION / 60))
    secs=$((DURATION % 60))

    TERM_WIDTH=$(tput cols 2>/dev/null || echo 80)
    BAR_WIDTH=$((TERM_WIDTH - 20))
    if [ $BAR_WIDTH -lt 10 ]; then BAR_WIDTH=10; fi

    filled=$(( (ELAPSED * BAR_WIDTH) / TOTAL ))
    unfilled=$(( BAR_WIDTH - filled ))

    filled_bar=$(printf "%${filled}s" "")
    filled_bar=${filled_bar// /█}

    unfilled_bar=$(printf "%${unfilled}s" "")
    unfilled_bar=${unfilled_bar// /░}

    printf "\r\033[32m[%s%s]\033[0m  ⏱️  \033[1;31m%02d:%02d\033[0m\033[K" \
        "$filled_bar" "$unfilled_bar" $mins $secs

    sleep 1
    ((DURATION--))
    ((ELAPSED++))
done

echo -e "\033[?25h"
echo -e "\nPomodoro finished. Take a break."

END_TIME=$(date +%H:%M:%S)
echo "$START_DATE, $START_TIME, $END_TIME, ${MINUTES}m" >> "$LOG_FILE"
echo "Session successfully logged to $LOG_FILE."