#!/bin/bash

LOG_FILE="$HOME/.pomodoro_history"
MINUTES=25
TAG="work"
SHOW_SUMMARY=false

ALLOWED_TAGS=("work" "study" "break")

contains_element() {
    local e match="$1"
    shift
    for e in "$@"; do
        [[ "$e" == "$match" ]] && return 0
    done
    return 1
}

while getopts "m:t:s" opt; do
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
        t)
            INPUT_TAG=$(echo "$OPTARG" | tr '[:upper:]' '[:lower:]')
            if contains_element "$INPUT_TAG" "${ALLOWED_TAGS[@]}"; then
                TAG="$INPUT_TAG"
            else
                echo -e "\033[1;31mError: Invalid tag '$OPTARG'.\033[0m"
                echo -e "Allowed tags are: \033[1;32mwork\033[0m, \033[1;32mbreak\033[0m, or \033[1;32mstudy\033[0m."
                exit 1
            fi
            ;;
        s) 
            SHOW_SUMMARY=true
            ;;
        *) echo "Usage: $0 [-m minutes] [-t work|break|study] [-s]"; 
        exit 1 
        ;;
    esac
done

# --- INTERACTIVE DASHBOARD REPORTING ---
if [ "$SHOW_SUMMARY" = true ]; then
    if [ ! -f "$LOG_FILE" ] || [ ! -s "$LOG_FILE" ]; then
        echo -e "\033[1;33mNo session history found yet. Go get some work done!\033[0m"
        exit 0
    fi

    echo -e "\033[1;36m====================================================\033[0m"
    echo -e "\033[1;36m             🎯 POMODORO FOCUS DASHBOARD            \033[0m"
    echo -e "\033[1;36m====================================================\033[0m"

    awk -F, '
    BEGIN {
        total_sessions = 0
        total_minutes = 0
        print "\033[1mDATE       | START    | END      | LENGTH   | CATEGORY\033[0m"
        print "----------------------------------------------------"
    }
    {
        date_col = $1; start_col = $2; end_col = $3; len_str = $4
        gsub(/m/, "", $4)
        tag_col = toupper($5)

        printf "%s | %s | %s | %-8s | %s\n", date_col, start_col, end_col, len_str, tag_col
        
        total_sessions++
        total_minutes += $4
    }
    END {
        print "----------------------------------------------------"
        printf "\033[1;32m📊 Summary: %d total sessions completed (%d focus minutes tracked)\033[0m\n", total_sessions, total_minutes
        print "\033[1;36m====================================================\033[0m"
    }' "$LOG_FILE"

    exit 0
fi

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
echo "$START_DATE, $START_TIME, $END_TIME, ${MINUTES}m, $TAG" >> "$LOG_FILE"
echo "Session successfully logged to $LOG_FILE under category: [$TAG]."