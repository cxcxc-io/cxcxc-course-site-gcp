#!/bin/bash
# 課程頁網站：Compute Engine 開機指令碼
# 每次開機都會執行：抓最新程式、同步照片、重新建立網站容器
# 照片值區名稱從機器的中繼資料 photos-bucket 讀取，這份檔案不用改
set -euxo pipefail
export HOME=/root
REPO_URL="https://github.com/cxcxc-io/cxcxc-course-site-gcp.git"
APP=/srv/course-site
PHOTOS=/srv/course-site-photos
LOGS=/var/log/course-site

# 1. 安裝 Docker 和 Git（裝過就跳過）
if ! command -v docker >/dev/null || ! command -v git >/dev/null; then
  apt-get update
  apt-get install -y docker.io git
fi
systemctl enable --now docker
mkdir -p "$PHOTOS" "$LOGS"

# 2. 下載最新程式
if [ -d "$APP/.git" ]; then
  git -C "$APP" fetch origin main
  git -C "$APP" reset --hard origin/main
else
  git clone "$REPO_URL" "$APP"
fi

# 3. 用機器的服務帳號，從 Cloud Storage 同步照片
BUCKET=$(curl -sf -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/instance/attributes/photos-bucket" || true)
if [ -n "$BUCKET" ]; then
  gcloud storage rsync --recursive "gs://$BUCKET/photos" "$PHOTOS" \
    || echo "照片同步失敗：檢查服務帳號有沒有讀取值區的權限"
else
  echo "沒有設定中繼資料 photos-bucket，跳過照片同步"
fi

# 4. 建映像檔、啟動網站
docker build -t course-site "$APP"
docker rm -f course-site 2>/dev/null || true
docker run -d --name course-site --restart always -p 80:80 \
  -v "$LOGS":/var/log/nginx \
  -v "$PHOTOS":/usr/share/nginx/html/photos:ro \
  course-site
echo "網站部署完成"
