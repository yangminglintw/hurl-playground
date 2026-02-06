# HTTP 方法測試
# 測試目的：驗證 PUT/DELETE/PATCH 方法支援

# 測試 1: PUT 請求
PUT {{host}}/put
Content-Type: application/json
{
    "id": 1,
    "name": "updated-resource"
}
HTTP 200
[Asserts]
jsonpath "$.json.id" == 1
jsonpath "$.json.name" == "updated-resource"


# 測試 2: DELETE 請求
DELETE {{host}}/delete
HTTP 200
[Asserts]
jsonpath "$.url" exists


# 測試 3: DELETE 請求帶 body（某些 API 支援）
DELETE {{host}}/delete
Content-Type: application/json
{
    "id": 123,
    "reason": "no longer needed"
}
HTTP 200
[Asserts]
jsonpath "$.json.id" == 123
jsonpath "$.json.reason" == "no longer needed"


# 測試 4: PATCH 請求
PATCH {{host}}/patch
Content-Type: application/json
{
    "field": "value",
    "partial": true
}
HTTP 200
[Asserts]
jsonpath "$.json.field" == "value"
jsonpath "$.json.partial" == true


# 測試 5: 使用 /anything 驗證所有方法
GET {{host}}/anything
HTTP 200
[Asserts]
jsonpath "$.method" == "GET"

PUT {{host}}/anything
HTTP 200
[Asserts]
jsonpath "$.method" == "PUT"

DELETE {{host}}/anything
HTTP 200
[Asserts]
jsonpath "$.method" == "DELETE"

PATCH {{host}}/anything
HTTP 200
[Asserts]
jsonpath "$.method" == "PATCH"
