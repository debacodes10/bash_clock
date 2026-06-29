#!/bin/bash

DURATION=$((25*60))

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

    printf "\r Time Remaining: \033[1;31m%02d:%02d\033[0m " $mins $secs

    sleep 1
    ((DURATION--))
done

echo -e "033[?25h"
echo -e "\nPomodoro finished. Take a break."