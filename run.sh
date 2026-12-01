#!/usr/bin/env bash
# Starts the suite (or another workflow: WORKFLOW=egress.yml) and waits for it, then prints one line per job and every
# RESULT and INFO line. Usage: ./run.sh [runner-label] [ref]
# Needs gh logged in with access to runnerli-ci/runnerli-test.
# ./run.sh ubuntu-latest runs the same suite on GitHub's runners as a baseline.
set -euo pipefail
LABEL=${1:-runnerli}
REF=${2:-main}
WORKFLOW=${WORKFLOW:-suite.yml}
R=runnerli-ci/runnerli-test

before=$(gh run list -R "$R" -w "$WORKFLOW" -L 1 --json databaseId -q '.[0].databaseId // 0')
gh workflow run "$WORKFLOW" -R "$R" --ref "$REF" -f runner="$LABEL"
while :; do
  id=$(gh run list -R "$R" -w "$WORKFLOW" -L 1 --json databaseId -q '.[0].databaseId // 0')
  [ "$id" != "$before" ] && break
  sleep 3
done
echo "run $id: https://github.com/$R/actions/runs/$id"
gh run watch "$id" -R "$R" --interval 30 >/dev/null || true
gh run view "$id" -R "$R" --json conclusion -q '"run '"$id"': " + .conclusion'

printf 'job\tconclusion\tduration_s\n'
gh run view "$id" -R "$R" --json jobs -q '.jobs[] | [.name, .conclusion, ((.completedAt|fromdate) - (.startedAt|fromdate))] | @tsv' | sort
# Job logs: "<job>\t<step>\t<timestamp> <line>"
gh run view "$id" -R "$R" --log 2>/dev/null \
  | awk -F'\t' '{ sub(/^[0-9T:.Z-]+ /, "", $3); if ($3 ~ /^(RESULT|INFO) /) print "[" $1 "] " $3 }' \
  | sort -u
