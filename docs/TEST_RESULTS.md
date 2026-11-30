
## C. Stack-level drill results — Docker Compose

The Docker Compose observability stack was started successfully.
Prometheus targets were UP, and Grafana, Loki, and Tempo were verified.

| Experiment | Fault start (UTC) | First alert pending | Page firing | Delivered (alert-sink/Slack) | Detection time | Budget consumed |
|---|---|---|---|---|---|---|
| Latency +400 ms | 13:52:54 | Not captured | Confirmed; timestamp not captured | Confirmed in alert-sink; timestamp not captured | Not measured | Not measured |
| Pod kill inventory | Not run | — | — | — | — | — |
| orders pod-failure | Not run | — | — | — | — | — |

### Latency drill observations

- Baseline traffic ran before fault injection.
- Inventory latency was increased by 400 ms.
- `CheckoutP95LatencyHigh` and `CheckoutLatencyFastBurn` fired.
- Both latency alerts were subsequently resolved.
- `CheckoutNoTraffic` was also resolved.
- All seven Prometheus alerts were inactive when checked after the drill.
- The drill's total elapsed time was approximately 39 minutes, although the configured sleeps total 12 minutes. The discrepancy remains unexplained.
- Alert transition timestamps and exact error-budget consumption were not captured.

### Live end-to-end alert delivery test — 2026-11-30

**Fault injection:** Inventory artificial latency was set to 400 ms with a 0% artificial error rate.

**Detection:** Prometheus detected checkout p95 latency above the 300 ms threshold. These alerts entered firing state:
- `CheckoutP95LatencyHigh` — warning
- `CheckoutLatencyFastBurn` — page
- `CheckoutLatencySlowBurn` — ticket

**Notification delivery:** Alertmanager successfully routed notifications to the bundled alert-sink:
- Warning notifications delivered through `/default`.
- Page notifications delivered through `/page`.

**Recovery:** Inventory latency and artificial error rate were reset to zero. Checkout p95 recovered to approximately 94.60 ms.

**Resolved notifications:** The alert-sink received resolved notifications for:
- `CheckoutP95LatencyHigh`
- `CheckoutLatencyFastBurn`

**Remaining alert:** `CheckoutLatencySlowBurn` was still firing at the final check. Full resolution was not verified because its longer rolling evaluation windows retained the earlier latency impact.

**Conclusion:** The live Prometheus → Alertmanager → alert-sink notification path was verified, including firing and resolved notification delivery.

### Screenshots to attach

1. RED overview during fault.
2. SLO dashboard showing latency and burn-rate behaviour.
3. Tempo waterfall showing the slow span.
4. Loki log line linked to its trace.
5. Alert delivered to alert-sink.
