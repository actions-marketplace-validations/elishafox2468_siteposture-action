#!/usr/bin/env bash
# SitePosture Website Security Headers Check — https://siteposture.domainposture-hq.workers.dev
set -uo pipefail
BASE="${SP_BASE:-https://siteposture.domainposture-hq.workers.dev}"
MIN="$(echo "${SP_MIN_GRADE:-B}" | tr '[:lower:]' '[:upper:]' | cut -c1)"
FRESH="false"; [ "${SP_FRESH:-true}" = "true" ] && FRESH="true"
rank() { case "$(echo "$1" | cut -c1)" in A) echo 5;; B) echo 4;; C) echo 3;; D) echo 2;; *) echo 1;; esac; }
MINR=$(rank "$MIN")
report="| Site | Grade | Score | Headers | HTTPS | Launch | Report |
|---|---|---|---|---|---|---|"
fail=0; lowest=""; lowr=9
IFS=$'\n'
for raw in $(echo "${SP_URLS:-}" | tr ',' '\n'); do
  url="$(echo "$raw" | xargs)"; [ -z "$url" ] && continue
  body=$(jq -nc --arg u "$url" --argjson f "$FRESH" '{url:$u, fresh:$f}')
  res=$(curl -sS -m 60 -X POST -H 'content-type: application/json' -H 'user-agent: siteposture-action/1' -d "$body" "$BASE/api/public/scan" || echo '{"error":"request failed"}')
  err=$(echo "$res" | jq -r '.error // empty' 2>/dev/null || echo "invalid response")
  if [ -n "$err" ]; then
    echo "::error title=SitePosture::$url: $err"; fail=1
    report="$report
| $url | error | - | - | - | - | $err |"; continue
  fi
  host=$(echo "$res" | jq -r '.host'); g=$(echo "$res" | jq -r '.grade'); s=$(echo "$res" | jq -r '.score')
  h=$(echo "$res" | jq -r '.headersScore'); t=$(echo "$res" | jq -r '.httpsScore'); l=$(echo "$res" | jq -r '.launchScore')
  link="$BASE/scan/$host"
  r=$(rank "$g"); if [ "$r" -lt "$lowr" ]; then lowr=$r; lowest=$g; fi
  if [ "$r" -lt "$MINR" ]; then
    echo "::error title=SitePosture::$host graded $g ($s/100), below minimum $MIN. Fixes: $link"; fail=1
    # list failing header checks
    echo "$res" | jq -r '.headers.items[]? | select(.status != "pass") | "  - \(.name): \(.recommendation)"' 2>/dev/null
  else
    echo "$host: $g ($s/100) — headers $h, https $t, launch $l"
  fi
  report="$report
| $host | **$g** | $s | $h | $t | $l | [details]($link) |"
done
report="$report

Scanned by [SitePosture]($BASE). Monitor sites continuously and get alerts on regressions: $BASE/pricing"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then printf '## SitePosture website security check\n\n%s\n' "$report" >> "$GITHUB_STEP_SUMMARY"; fi
if [ -n "${GITHUB_OUTPUT:-}" ]; then
  { echo "report<<SPEOF"; echo "$report"; echo "SPEOF"; echo "lowest-grade=$lowest"; } >> "$GITHUB_OUTPUT"
fi
exit $fail
