#!/usr/bin/env bash
# Step 4: confirm raw failed-login events and generated alerts
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
set -a; source "$HERE/../.env"; set +a

echo "== failed SSH logins, last 15m (raw events) =="
curl -s -u "${ELASTIC_USER}:${ELASTIC_PASSWORD}" -H 'Content-Type: application/json' \
  "${ES_URL}/filebeat-*/_search?size=0" -d '{
  "query":{"bool":{"filter":[
    {"term":{"event.outcome":"failure"}},
    {"term":{"event.category":"authentication"}},
    {"range":{"@timestamp":{"gte":"now-15m"}}}]}},
  "aggs":{"by_ip":{"terms":{"field":"source.ip"}}}}' | python3 -m json.tool

echo "== alerts generated =="
curl -s -u "${ELASTIC_USER}:${ELASTIC_PASSWORD}" \
  "${ES_URL}/.alerts-security.alerts-*/_count" | python3 -m json.tool
