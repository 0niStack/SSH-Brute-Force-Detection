# Rendered by 02-configure-filebeat.sh (envsubst)
filebeat.config.modules:
  path: ${path.config}/modules.d/*.yml
  reload.enabled: true

setup.kibana:
  host: "${KIBANA_URL}"
  username: "${ELASTIC_USER}"
  password: "${ELASTIC_PASSWORD}"

output.elasticsearch:
  hosts: ["${ES_URL}"]
  username: "${ELASTIC_USER}"
  password: "${ELASTIC_PASSWORD}"

processors:
  - add_host_metadata: ~
