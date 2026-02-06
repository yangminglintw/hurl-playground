# 回應擷取與跨請求傳遞測試
# 測試目的：驗證 JSONPath 提取和跨請求變數傳遞

# 測試 1: 從回應擷取值並在下一個請求使用
# 第一步：發送請求，擷取回傳的 origin IP
GET {{host}}/ip
HTTP 200
[Captures]
client_ip: jsonpath "$.origin"


# 第二步：使用擷取的 IP 在下一個請求
POST {{host}}/post
Content-Type: application/json
{
    "captured_ip": "{{client_ip}}",
    "message": "IP was captured from previous request"
}
HTTP 200
[Asserts]
jsonpath "$.json.captured_ip" exists
jsonpath "$.json.message" == "IP was captured from previous request"


# 測試 2: 擷取多個值
GET {{host}}/get?id=42&name=test
HTTP 200
[Captures]
request_id: jsonpath "$.args.id"
request_name: jsonpath "$.args.name"
request_url: jsonpath "$.url"


# 使用擷取的多個值
POST {{host}}/anything
Content-Type: application/json
{
    "id": "{{request_id}}",
    "name": "{{request_name}}",
    "original_url": "{{request_url}}"
}
HTTP 200
[Asserts]
jsonpath "$.json.id" == "42"
jsonpath "$.json.name" == "test"
jsonpath "$.json.original_url" exists


# 測試 3: 擷取 header 值
GET {{host}}/response-headers?X-Custom-Id=abc123
HTTP 200
[Captures]
custom_id: header "X-Custom-Id"

POST {{host}}/post
Content-Type: application/json
{
    "header_value": "{{custom_id}}"
}
HTTP 200
[Asserts]
jsonpath "$.json.header_value" == "abc123"


# 測試 4: 模擬 API 工作流程 - 建立資源後查詢
# 步驟 1: 模擬建立資源（使用 /anything 回傳我們的請求）
POST {{host}}/anything
Content-Type: application/json
{
    "action": "create",
    "resource": "user",
    "data": {
        "name": "John Doe",
        "email": "john@example.com"
    }
}
HTTP 200
[Captures]
# 擷取 httpbin 產生的請求 URL 作為「資源 ID」
created_url: jsonpath "$.url"

# 步驟 2: 使用擷取的資訊進行後續請求
POST {{host}}/anything
Content-Type: application/json
{
    "action": "verify",
    "reference_url": "{{created_url}}"
}
HTTP 200
[Asserts]
jsonpath "$.json.action" == "verify"
jsonpath "$.json.reference_url" exists
