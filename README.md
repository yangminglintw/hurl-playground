# Hurl Playground

Hurl HTTP API 測試工具評估專案。

## 快速開始

```bash
# 啟動本地 httpbin
docker compose up -d httpbin

# 執行所有測試
docker compose run --rm hurl hurl --test \
  --variable host=http://httpbin:80 \
  basics/*.hurl chaining/*.hurl retry/*.hurl auth/*.hurl advanced/*.hurl

# 產生 HTML 報告
docker compose run --rm hurl hurl --test \
  --variable host=http://httpbin:80 \
  --report-html /reports \
  basics/*.hurl chaining/*.hurl retry/*.hurl auth/*.hurl advanced/*.hurl

# 清理
docker compose down
```

## 目錄結構

```
tests/
├── basics/         # 基礎功能測試 (GET/POST/Headers)
├── chaining/       # 請求鏈接測試 (變數、回應擷取)
├── retry/          # 重試與輪詢測試
├── auth/           # 認證機制測試
└── advanced/       # 進階功能 (斷言、過濾器)
```

## 測試 API

所有測試使用本地 httpbin (Docker)：

| 測試類型 | httpbin 端點 |
|----------|--------------|
| 基礎功能 | `/get`, `/post`, `/headers` |
| 請求鏈接 | `/anything`（回傳請求內容） |
| 重試輪詢 | `/status/{code}`, `/delay/{seconds}` |
| 認證機制 | `/basic-auth/...`, `/bearer` |
