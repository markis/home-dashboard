#!/usr/bin/env bash
# Render coverage.out as a Markdown table. CI (check.yml, via the shared
# markis/.github hk-check workflow's `after` input) appends it to the job
# summary; locally it prints to stdout.
set -euo pipefail

if [[ ! -f coverage.out ]]; then
  echo "No coverage profile written, skipping summary"
  exit 0
fi

summary="${GITHUB_STEP_SUMMARY:-/dev/stdout}"

{
  echo "### Coverage report"
  echo
  mod="$(go list -m)"
  go tool cover -func=coverage.out | awk -F'\t' -v mod="$mod" '
    BEGIN {
      print "| File | Function | Coverage |"
      print "|------|----------|----------|"
    }
    { sub("^" mod "/", "", $1) }
    /^total:/ {
      for (i = NF; i > 0; i--) if ($i != "") { total = $i; break }
      next
    }
    {
      n = 0
      for (i = 1; i <= NF; i++) if ($i != "") f[++n] = $i
      split(f[1], loc, ":")
      printf "| `%s:%s` | %s | %s |\n", loc[1], loc[2], f[2], f[3]
    }
    END {
      if (total != "") {
        print ""
        printf "**Total:** %s\n", total
      }
    }'
} >> "$summary"
