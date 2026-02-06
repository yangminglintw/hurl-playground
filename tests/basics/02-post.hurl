# POST 請求測試
# 測試目的：驗證 POST 請求和 JSON body 處理

# 測試 1: POST JSON body
POST {{host}}/post
Content-Type: application/json
{
    "name": "hurl",
    "type": "testing-tool",
    "features": ["assertions", "chaining", "retry"]
}
HTTP 200
[Asserts]
jsonpath "$.json.name" == "hurl"
jsonpath "$.json.type" == "testing-tool"
jsonpath "$.json.features" count == 3


# 測試 2: POST form data
POST {{host}}/post
[FormParams]
username: testuser
password: secret123
HTTP 200
[Asserts]
jsonpath "$.form.username" == "testuser"
jsonpath "$.form.password" == "secret123"


# 測試 3: POST 空 body
POST {{host}}/post
HTTP 200
[Asserts]
jsonpath "$.data" == ""


# 測試 4: POST 到 /anything 端點（回傳完整請求資訊）
POST {{host}}/anything
Content-Type: application/json
X-Test-Header: test-value
{
    "message": "hello from hurl"
}
HTTP 200
[Asserts]
jsonpath "$.method" == "POST"
jsonpath "$.headers.Content-Type" == "application/json"
jsonpath "$.headers.X-Test-Header" == "test-value"
jsonpath "$.json.message" == "hello from hurl"
