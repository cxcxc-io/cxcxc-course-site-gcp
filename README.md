# cxcxc-course-site-gcp：認證課程事業部的課程產品頁（GCP 版）

三個靜態網頁＋一份資料檔，用 Nginx 容器提供。

- `site/index.html`：首頁，課程列表
- `site/aws-saa.html`、`site/gcp-ace.html`：課程頁（梯次表、評價、照片）
- `site/data/courses.json`：所有課程的梯次與評價；要追加或更新資料，改這份就好
- `site/photos/`：課程照片範例檔，下載後照同樣路徑（photos/aws-saa/…、photos/gcp-ace/…）上傳到 Cloud Storage。容器打包時不會包含這些照片（.dockerignore）
- `nginx/default.conf`：Nginx 設定，存取紀錄用 JSON 格式

## 在 Cloud Shell 執行

```bash
git clone https://github.com/cxcxc-io/cxcxc-course-site-gcp.git
cd cxcxc-course-site-gcp
docker build -t course-site .
docker run --rm -p 8080:80 course-site
```

再按 Cloud Shell 右上角的「網頁預覽」，選 8080 埠。照片還沒放上 Cloud Storage 之前，課程頁會顯示破圖，這是正常的。
