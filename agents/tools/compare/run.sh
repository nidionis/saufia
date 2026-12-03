#!/usr/bin/env bash
set -euo pipefail

left=$1
if (($# > 1)); then right=$2; else right=$(cat); fi
left=$(printf '%s' "$left" | tr '[:upper:]' '[:lower:]' | tr -cs '[:alnum:]' '\n' | sort -u)
right=$(printf '%s' "$right" | tr '[:upper:]' '[:lower:]' | tr -cs '[:alnum:]' '\n' | sort -u)
common=$(comm -12 <(printf '%s\n' "$left" | sed '/^$/d') <(printf '%s\n' "$right" | sed '/^$/d') | wc -l)
total=$(printf '%s\n%s\n' "$left" "$right" | sed '/^$/d' | sort -u | wc -l)
awk -v common="$common" -v total="$total" 'BEGIN { printf "%.3f\n", total ? common / total : 0 }'
