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
set +x

# 角色剛給的時候要一兩分鐘才生效，沒過就等一下再重啟檢查
for i in $(seq 8); do
  sleep 15
  if journalctl -u google-cloud-ops-agent --no-pager -n 40 | grep "API Check" | tail -1 | grep -q PASS; then
    break
  fi
  echo "角色還沒生效，重啟後再檢查（第 $i 次）"
  systemctl restart google-cloud-ops-agent
done

journalctl -u google-cloud-ops-agent --no-pager -n 40 | grep "Check\] Result" | tail -3
echo "送 Log 的程式：$(systemctl is-active google-cloud-ops-agent-fluent-bit)"
echo "送指標的程式：$(systemctl is-active google-cloud-ops-agent-opentelemetry-collector)"
