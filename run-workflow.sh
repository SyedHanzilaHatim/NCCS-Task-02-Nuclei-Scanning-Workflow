#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "[1/3] Checking required tools..."

for tool in httpx nuclei jq; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: $tool is not installed or not in PATH."
        exit 1
    fi
done

if [[ ! -s live-targets.txt ]]; then
    echo "ERROR: live-targets.txt is missing or empty."
    exit 1
fi

echo "[2/3] Probing HTTP services with httpx..."

httpx -l live-targets.txt -silent -o httpx-live.txt

if [[ ! -s httpx-live.txt ]]; then
    echo "ERROR: httpx did not identify any responsive HTTP targets."
    exit 1
fi

echo "[3/3] Scanning responsive targets with Nuclei..."

nuclei -l httpx-live.txt \
    -t templates/exposed-panel.yaml,templates/log4shell-version.yaml,templates/error-disclosure.yaml \
    -jsonl -o workflow-results.jsonl

if [[ ! -s workflow-results.jsonl ]]; then
    echo "No findings were written to workflow-results.jsonl."
    exit 0
fi

jq -r '
    .["template-id"] as $id |
    .info.severity as $severity |
    .["matched-at"] as $url |
    "\($id) | \($severity) | \($url)"
' workflow-results.jsonl > findings-summary.txt

echo
echo "Workflow completed."
echo "JSON results: workflow-results.jsonl"
echo "Readable summary: findings-summary.txt"
echo
cat findings-summary.txt
