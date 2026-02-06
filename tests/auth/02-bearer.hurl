# Bearer Token 認證測試
# 測試目的：驗證 Bearer Token 支援

# 測試 1: 使用 Bearer Token 認證
# httpbin /bearer 端點會檢查 Authorization header
GET {{host}}/bearer
Authorization: Bearer my-secret-token-12345
HTTP 200
[Asserts]
jsonpath "$.authenticated" == true
jsonpath "$.token" == "my-secret-token-12345"


# 測試 2: 未提供 Token 應該失敗
GET {{host}}/bearer
HTTP 401


# 測試 3: 使用變數傳入 Token
# 執行方式: hurl --variable token=my-token 02-bearer.hurl
# 注意：如果沒有提供 token 變數，使用預設值
GET {{host}}/bearer
Authorization: Bearer test-token-for-evaluation
HTTP 200
[Asserts]
jsonpath "$.authenticated" == true


# 測試 4: 模擬 OAuth 風格的 API 呼叫
POST {{host}}/anything
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IlRlc3QgVXNlciJ9.signature
Content-Type: application/json
{
    "action": "get_user_profile"
}
HTTP 200
[Asserts]
jsonpath "$.headers.Authorization" startsWith "Bearer eyJ"
jsonpath "$.json.action" == "get_user_profile"


# 測試 5: 驗證 Token 在 headers 中正確傳送
GET {{host}}/headers
Authorization: Bearer abc123xyz
X-Api-Version: v1
HTTP 200
[Asserts]
jsonpath "$.headers.Authorization" == "Bearer abc123xyz"
jsonpath "$.headers.X-Api-Version" == "v1"


# 測試 6: 從前一個請求擷取 Token 並使用
# 模擬：先登入取得 token，再用 token 呼叫 API
# 步驟 1: 模擬登入（httpbin 會回傳我們送的資料）
POST {{host}}/anything
Content-Type: application/json
{
    "username": "testuser",
    "password": "testpass"
}
HTTP 200
[Captures]
# 在真實 API 中，這會擷取回傳的 token
# 這裡我們從 url 擷取一個值來模擬
simulated_token: jsonpath "$.url"

# 步驟 2: 使用擷取的「token」呼叫另一個端點
GET {{host}}/headers
Authorization: Bearer {{simulated_token}}
HTTP 200
[Asserts]
jsonpath "$.headers.Authorization" startsWith "Bearer http"
