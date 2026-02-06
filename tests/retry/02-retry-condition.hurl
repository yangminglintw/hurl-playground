# 條件重試測試
# 測試目的：驗證基於 assertion 失敗的重試行為

# 測試 1: 成功的 assertion（無需重試）
GET {{host}}/get?status=ready
[Options]
retry: 5
retry-interval: 500
HTTP 200
[Asserts]
jsonpath "$.args.status" == "ready"


# 測試 2: 重試搭配多個 assertions
GET {{host}}/anything
[Options]
retry: 3
HTTP 200
[Asserts]
jsonpath "$.method" == "GET"
header "Content-Type" contains "application/json"


# 測試 3: 模擬非同步 API 輪詢場景
# 說明：實際應用中，這會用於等待非同步作業完成
# httpbin 不支援真正的狀態變更，但我們可以驗證語法
POST {{host}}/anything
Content-Type: application/json
[Options]
retry: 3
retry-interval: 1000
{
    "action": "check_status",
    "job_id": "job-12345"
}
HTTP 200
[Asserts]
jsonpath "$.method" == "POST"
jsonpath "$.json.job_id" == "job-12345"


# 測試 4: 結合 capture 和 retry
# 先擷取值，然後在需要重試的請求中使用
GET {{host}}/uuid
HTTP 200
[Captures]
request_uuid: jsonpath "$.uuid"

POST {{host}}/anything
Content-Type: application/json
[Options]
retry: 2
retry-interval: 500
{
    "correlation_id": "{{request_uuid}}",
    "check": "polling"
}
HTTP 200
[Asserts]
jsonpath "$.json.correlation_id" exists
jsonpath "$.json.check" == "polling"


# 測試 5: 實際輪詢模式範例
# 這展示了如何撰寫輪詢邏輯（即使 httpbin 總是立即回應）

# Step 1: 提交作業
POST {{host}}/anything
Content-Type: application/json
{
    "action": "submit_job",
    "type": "data_processing"
}
HTTP 200
[Captures]
job_url: jsonpath "$.url"

# Step 2: 輪詢作業狀態（模擬）
GET {{host}}/anything?job_status=completed
[Options]
retry: 5
retry-interval: 1000
HTTP 200
[Asserts]
jsonpath "$.args.job_status" == "completed"
