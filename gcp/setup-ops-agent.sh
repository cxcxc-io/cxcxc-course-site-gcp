#!/bin/bash
# 安裝 Ops Agent 並套用網站的設定
# 先確認機器的服務帳號有「記錄寫入者」「監控指標寫入者」兩個角色，再執行：
#   sudo bash /srv/course-site/gcp/setup-ops-agent.sh
set -euxo pipefail
cd /tmp
curl -sSO https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.sh
bash add-google-cloud-ops-agent-repo.sh --also-install
cp /srv/course-site/gcp/ops-agent.yaml /etc/google-cloud-ops-agent/config.yaml
systemctl restart google-cloud-ops-agent
systemctl status "google-cloud-ops-agent*" --no-pager
