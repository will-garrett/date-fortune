#!/usr/bin/env bash

set -euo pipefail

MODEL="gpt-oss:20b"
OUTDIR="fortunes"
API_URL="http://localhost:11434/api/generate"

mkdir -p "$OUTDIR"

# ---- Timing setup ----
SCRIPT_START=$(date +%s)
TOTAL_DAYS=366
COMPLETED=0

format_time () {
  local T=$1
  printf '%02dh:%02dm:%02ds\n' $((T/3600)) $((T%3600/60)) $((T%60))
}

generate_fortune () {
  local month="$1"
  local day="$2"

  local date_str="2024-${month}-${day}"
  local weekday
  weekday=$(date -d "$date_str" +"%A")

  local prompt
  prompt=$(
    cat <<EOF
Today is ${weekday}, Month: ${month} Day: ${day}.

Consider the seasonal context and any lesser-known informal holidays
observances, or themes that are on this date.

Write a short professional fortune (2-5 sentences) or greeting with a touch of whimsy. 
Pick a theme from the list of interests and write a fortune about it.

Interests can include:

- Software Engineering
- Artificial Intelligence
- Linux
- Science Fiction
- History
- Philosophy
- Music
- Art
- Literature
- Philosophy
- Psychology
- Sociology
- Economics
- Geography
- Biology
- Chemistry
- Physics
- Astronomy
- Meteorology
- Geology
- Mathematics
- Statistics
- Religion
- Mythology
- Folklore
- Legend
- Myth
- Legend
- Myth
- Legend
- Myth

Only provide the fortune text. Do not include explanations or metadata.
EOF
  )

  curl -s "$API_URL" \
    -H "Content-Type: application/json" \
    -d "$(jq -n \
      --arg model "$MODEL" \
      --arg prompt "$prompt" \
      '{model: $model, prompt: $prompt, stream: false}')" \
    | jq -r '.response'
}

# ---- Date loop ----
current="2024-01-01"
end="2024-12-31"

while [[ "$current" != "$(date -I -d "$end + 1 day")" ]]; do
  month=$(date -d "$current" +"%m")
  day=$(date -d "$current" +"%d")

  outfile="${OUTDIR}/${month}-${day}.txt"

  START_GEN=$(date +%s)

  generate_fortune "$month" "$day" > "$outfile"

  END_GEN=$(date +%s)
  GEN_TIME=$((END_GEN - START_GEN))

  COMPLETED=$((COMPLETED + 1))

  ELAPSED=$((END_GEN - SCRIPT_START))
  AVG_TIME=$((ELAPSED / COMPLETED))
  REMAINING=$((TOTAL_DAYS - COMPLETED))
  ETA=$((AVG_TIME * REMAINING))

  printf "📅 %s-%s | Gen: %2ds | Done: %3d/%d | Elapsed: %s | ETA: %s\n" \
    "$month" "$day" \
    "$GEN_TIME" \
    "$COMPLETED" "$TOTAL_DAYS" \
    "$(format_time "$ELAPSED")" \
    "$(format_time "$ETA")"

  current=$(date -I -d "$current + 1 day")
done

TOTAL_TIME=$(( $(date +%s) - SCRIPT_START ))

echo "✅ All 366 fortunes generated in ./${OUTDIR}"
echo "⏱ Total time: $(format_time "$TOTAL_TIME")"

