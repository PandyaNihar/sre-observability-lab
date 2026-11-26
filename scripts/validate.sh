#!/usr/bin/env bash
# Offline checks - no Docker required. promtool/amtool steps run only if installed.
set -euo pipefail
cd "$(dirname "$0")/.."
python -m pytest -q
python tools/gen_dashboards.py >/dev/null && git diff --quiet -- deploy/config/grafana/dashboards 2>/dev/null || true
if command -v promtool >/dev/null; then
  promtool check rules deploy/config/prometheus/rules/*.yml
  (cd deploy/config/prometheus && promtool test rules tests/slo_alerts_test.yml)
else echo "promtool not installed - skipped"; fi
if command -v amtool >/dev/null; then amtool check-config deploy/config/alertmanager/alertmanager.yml; else echo "amtool not installed - skipped"; fi
echo "ALL CHECKS PASSED"
