#!/bin/bash

month=$(date +%m)
day=$(date +%d)
fortune_file="fortunes/${month}-${day}.txt"

if [[ -f "$fortune_file" ]]; then
    fortune=$(cat "$fortune_file")
else
    fortune="No fortune found for today (${month}-${day})."
fi

hostname=$(hostname)
os=$(uname -o 2>/dev/null || uname -s)

echo "Greetings from, $hostname on $(date +'%Y-%m-%d'),"
echo "$fortune"
