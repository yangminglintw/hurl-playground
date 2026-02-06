# 基礎 GET 請求測試
# 測試目的：驗證基本 GET 語法和回應處理

# 測試 1: 簡單 GET 請求
GET {{host}}/get
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$.url" exists


# 測試 2: GET 請求帶 Query Parameters
GET {{host}}/get?name=hurl&version=4
HTTP 200
[Asserts]
jsonpath "$.args.name" == "hurl"
jsonpath "$.args.version" == "4"


# 測試 3: GET 請求帶自訂 Headers
GET {{host}}/get
X-Custom-Header: my-value
User-Agent: Hurl-Test/1.0
HTTP 200
[Asserts]
jsonpath "$.headers.X-Custom-Header" == "my-value"
jsonpath "$.headers.User-Agent" == "Hurl-Test/1.0"


# 測試 4: 驗證 Headers - 使用 /get 端點回傳請求 headers
GET {{host}}/get
Accept: application/json
HTTP 200
[Asserts]
jsonpath "$.headers.Accept" == "application/json"
jsonpath "$.headers.Host" exists
