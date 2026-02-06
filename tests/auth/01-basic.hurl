# Basic Authentication 測試
# 測試目的：驗證 HTTP Basic Auth 支援

# 測試 1: 使用正確的 Basic Auth 認證
# httpbin /basic-auth/{user}/{passwd} 端點會驗證認證
GET {{host}}/basic-auth/testuser/testpass
[Options]
user: testuser:testpass
HTTP 200
[Asserts]
jsonpath "$.authenticated" == true
jsonpath "$.user" == "testuser"


# 測試 2: 手動設定 Authorization header（Base64 編碼）
# testuser:testpass 的 Base64 = dGVzdHVzZXI6dGVzdHBhc3M=
GET {{host}}/basic-auth/testuser/testpass
Authorization: Basic dGVzdHVzZXI6dGVzdHBhc3M=
HTTP 200
[Asserts]
jsonpath "$.authenticated" == true


# 測試 3: 未提供認證時應該失敗
GET {{host}}/basic-auth/testuser/testpass
HTTP 401


# 測試 4: 錯誤的密碼應該失敗
GET {{host}}/basic-auth/testuser/testpass
[Options]
user: testuser:wrongpassword
HTTP 401


# 測試 5: 使用不同的使用者/密碼組合
GET {{host}}/basic-auth/admin/secret123
[Options]
user: admin:secret123
HTTP 200
[Asserts]
jsonpath "$.authenticated" == true
jsonpath "$.user" == "admin"
