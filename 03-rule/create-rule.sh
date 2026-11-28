#!/usr/bin/env bash
# Step 2: create the detection rule in Kibana via API
# Meaning: every 60s, if one source IP has >= 3 SSH login failures -> alert
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
set -a; source "$HERE/../.env"; set +a

# create detection engine index (idempotent)
curl -s -u "${ELASTIC_USER}:${ELASTIC_PASSWORD}" -H 'kbn-xsrf: true' \
  -X POST "${KIBANA_URL}/api/detection_engine/index" >/dev/null || true

curl -s -u "${ELASTIC_USER}:${ELASTIC_PASSWORD}" \
  -H 'kbn-xsrf: true' -H 'Content-Type: application/json' \
  -X POST "${KIBANA_URL}/api/detection_engine/rules" \
  -d @"$HERE/rule.json" | python3 -m json.tool || true

echo
echo "Rule created. Kibana -> Security -> Rules"
