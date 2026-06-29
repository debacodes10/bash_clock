#!/bin/bash

DURATION=$((2*60))
BAR_WIDTH=200

TOTAL=$DURATION
ELAPSED=0

cleanup() {
    echo -e "\033[?25h"
    echo -e "\nTimer stopped."
    exit 0
}
trap cleanup SIGINT SIGTERM

echo -e "\033[?25l"

while [ $DURATION -gt 0 ]; do
    mins=$((DURATION / 60))
    secs=$((DURATION % 60))

    filled=$(( (ELAPSED * BAR_WIDTH) / TOTAL ))
    unfilled=$(( BAR_WIDTH - filled ))

    filled_bar=$(printf '█%.0s' $(seq 1 $filled 2>/dev/null))
    unfilled_bar=$(printf '░%.0s' $(seq 1 $unfilled 2>/dev/null))

    printf "\r\033[32m[%s%s]\033[0m  ⏱️  \033[1;31m%02d:%02d\033[0m" \
        "$filled_bar" "$unfilled_bar" $mins $secs

    sleep 1
    ((DURATION--))
    ((ELAPSED++))
done

echo -e "\033[?25h"
echo -e "\nPomodoro finished. Take a break."