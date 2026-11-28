#!/usr/bin/env bash
# Step 1a: install Filebeat on the Linux machine (the SSH target)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
set -a; source "$ROOT/.env"; set +a
VER="${STACK_VERSION:-9.4.0}"
ARCH="$(dpkg --print-architecture)"   # amd64 / arm64
DEB="filebeat-${VER}-${ARCH}.deb"

curl -L -O "https://artifacts.elastic.co/downloads/beats/filebeat/${DEB}"
sudo dpkg -i "${DEB}"
rm -f "${DEB}"

# Make sure sshd writes /var/log/auth.log (needs rsyslog on minimal images)
if [ ! -f /var/log/auth.log ]; then
  sudo apt-get install -y rsyslog
  sudo systemctl enable --now rsyslog
  sudo systemctl restart ssh || sudo systemctl restart sshd
fi
echo "Filebeat ${VER} installed."
