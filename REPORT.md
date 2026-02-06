# Hurl 測試報告

**測試日期**: 2026-02-04 20:30:27 (UTC+8)

## 測試結果摘要

| 指標 | 數值 |
|------|------|
| 執行測試數 | 11 |
| 成功 | 11 (100%) |
| 失敗 | 0 (0%) |
| 總執行時間 | 4.668 秒 |

## 詳細測試結果

| 測試檔案 | 狀態 | 執行時間 |
|----------|------|----------|
| tests/basics/01-get.hurl | :white_check_mark: 成功 | 0.126s |
| tests/basics/02-post.hurl | :white_check_mark: 成功 | 0.103s |
| tests/basics/03-methods.hurl | :white_check_mark: 成功 | 0.163s |
| tests/chaining/01-variables.hurl | :white_check_mark: 成功 | 0.089s |
| tests/chaining/02-extraction.hurl | :white_check_mark: 成功 | 0.187s |
| tests/retry/01-retry-basic.hurl | :white_check_mark: 成功 | 3.086s |
| tests/retry/02-retry-condition.hurl | :white_check_mark: 成功 | 0.172s |
| tests/auth/01-basic.hurl | :white_check_mark: 成功 | 0.136s |
| tests/auth/02-bearer.hurl | :white_check_mark: 成功 | 0.185s |
| tests/advanced/01-assertions.hurl | :white_check_mark: 成功 | 0.218s |
| tests/advanced/02-filters.hurl | :white_check_mark: 成功 | 0.203s |

## 測試範圍與功能覆蓋

### 1. 基礎功能 (basics/)

測試 HTTP 基本操作：

```hurl
# 簡單 GET 請求
GET {{host}}/get
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.url" exists

# GET 請求帶 Query Parameters
GET {{host}}/get?name=hurl&version=4
HTTP 200
[Asserts]
jsonpath "$.args.name" == "hurl"
jsonpath "$.args.version" == "4"
```

**覆蓋項目**:
- GET/POST/PUT/PATCH/DELETE 方法
- Query parameters
- 自訂 Headers
- JSON body 提交

### 2. 請求鏈接 (chaining/)

測試跨請求變數傳遞：

```hurl
# 從回應擷取值
GET {{host}}/ip
HTTP 200
[Captures]
client_ip: jsonpath "$.origin"

# 在下一個請求使用
POST {{host}}/post
Content-Type: application/json
{
    "captured_ip": "{{client_ip}}"
}
HTTP 200
```

**覆蓋項目**:
- 變數定義與使用
- JSONPath 擷取
- Header 擷取
- 跨請求資料傳遞

### 3. 重試與輪詢 (retry/)

測試重試機制與條件等待：

**覆蓋項目**:
- `--retry` 參數
- `[Options] retry` 區塊
- 條件式重試（等待特定狀態碼）

### 4. 認證機制 (auth/)

測試 HTTP 認證：

**覆蓋項目**:
- Basic Authentication (`[BasicAuth]`)
- Bearer Token Authentication
- Authorization header

### 5. 進階功能 (advanced/)

測試斷言與過濾器：

```hurl
# 多種斷言類型
POST {{host}}/anything
Content-Type: application/json
{
    "count": 100,
    "items": ["apple", "banana", "cherry"]
}
HTTP 200
[Asserts]
status == 200
header "Content-Type" contains "application/json"
jsonpath "$.json.count" == 100
jsonpath "$.json.items" count == 3
jsonpath "$.json.items[0]" == "apple"
```

**覆蓋項目**:
- 狀態碼斷言
- Header 斷言
- JSONPath 斷言（存在性、比較、正則）
- 陣列操作（count、索引存取）
- 過濾器（split、nth、replace）

## 評估結論

### 優點

1. **語法簡潔** - 接近 HTTP 原始格式，學習曲線低
2. **斷言強大** - 支援多種比較運算、正則、JSONPath
3. **請求鏈接** - 變數擷取與傳遞機制完善
4. **CI 友好** - 純文字格式，易於版控與 diff
5. **Docker 整合** - 官方提供容器映像

### 限制

1. **無 GUI** - 純 CLI 工具，調試需依賴 `--verbose`
2. **無程式化擴展** - 不像 Postman 可嵌入 JavaScript
3. **報告格式有限** - 僅支援 HTML/JSON/JUnit

### 適用場景

- API 整合測試
- CI/CD pipeline 中的 HTTP 端點驗證
- 煙霧測試（Smoke Testing）
- 文件化 API 行為

## 環境資訊

- **Hurl 版本**: 6.1.1 (Docker image)
- **測試目標**: httpbin (本地 Docker)
- **作業系統**: macOS (Darwin)
