#!/usr/bin/env bash
# Step 1b: configure Filebeat, enable modules, load assets, test output
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
set -a; source "$HERE/../.env"; set +a

envsubst '${KIBANA_URL} ${ES_URL} ${ELASTIC_USER} ${ELASTIC_PASSWORD}' \
  < "$HERE/filebeat.yml.tpl" | sudo tee /etc/filebeat/filebeat.yml >/dev/null
sudo chmod 600 /etc/filebeat/filebeat.yml

sudo filebeat modules enable system apache
sudo cp "$HERE/system.yml" /etc/filebeat/modules.d/system.yml
sudo cp "$HERE/apache.yml" /etc/filebeat/modules.d/apache.yml

sudo filebeat test config
sudo filebeat setup            # index template, ingest pipelines, dashboards
sudo filebeat test output

sudo systemctl enable --now filebeat
sudo systemctl restart filebeat
echo "Filebeat running. Check: sudo systemctl status filebeat"
