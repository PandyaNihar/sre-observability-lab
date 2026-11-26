#!/usr/bin/env bash
# Scripted incident drill for docker-compose. Writes a UTC timeline you can paste into the postmortem.
set -euo pipefail
cd "$(dirname "$0")/.."
LOG="docs/results/drill-$(date -u +%Y%m%dT%H%M%SZ).log"
say(){ echo "$(date -u +%H:%M:%SZ)  $*" | tee -a "$LOG"; }
FAULT(){ curl -s -XPOST localhost:8083/admin/fault -H 'content-type: application/json' -d "$1" >/dev/null; }
say "DRILL START - baseline traffic (loadgen container keeps 10 rps running)"
sleep "${BASELINE:-120}"
say "FAULT INJECTED - inventory +400 ms latency (checkout SLO threshold is 300 ms)"
FAULT '{"latency_ms":400,"error_rate":0}'
sleep "${FAULT_FOR:-420}"
say "FAULT REMOVED - latency back to normal"
FAULT '{"latency_ms":0,"error_rate":0}'
sleep "${RECOVER:-180}"
say "DRILL END. Now check: when did Prometheus alerts go Pending/Firing? when did alert-sink print them? (curl localhost:5001)"
curl -s localhost:5001 | tee -a "$LOG"
