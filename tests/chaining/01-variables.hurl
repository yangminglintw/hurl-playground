# 變數使用測試
# 測試目的：驗證變數定義和替換功能

# 測試 1: 使用外部變數 (透過 --variable 傳入)
# 執行方式: hurl --variable host=http://httpbin:80 01-variables.hurl
GET {{host}}/get?source=hurl
HTTP 200
[Asserts]
jsonpath "$.args.source" == "hurl"


# 測試 2: 在 body 中使用變數
POST {{host}}/post
Content-Type: application/json
{
    "endpoint": "{{host}}",
    "test": "variable-in-body"
}
HTTP 200
[Asserts]
jsonpath "$.json.endpoint" contains "localhost"
jsonpath "$.json.test" == "variable-in-body"


# 測試 3: 在 header 中使用變數 - 驗證變數傳遞
GET {{host}}/get
HTTP 200
[Asserts]
jsonpath "$.url" contains "localhost"
