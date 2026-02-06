# 進階斷言測試
# 測試目的：驗證 Hurl 的各種斷言語法

# 測試 1: 狀態碼斷言
GET {{host}}/status/201
HTTP 201

GET {{host}}/status/204
HTTP 204

GET {{host}}/status/404
HTTP 404


# 測試 2: Header 斷言
GET {{host}}/response-headers?X-Custom=value123
HTTP 200
[Asserts]
header "X-Custom" == "value123"
header "Content-Type" contains "json"


# 測試 3: JSONPath 斷言 - 基本比較
GET {{host}}/get?count=42&active=true&name=hurl
HTTP 200
[Asserts]
jsonpath "$.args.count" == "42"
jsonpath "$.args.active" == "true"
jsonpath "$.args.name" == "hurl"


# 測試 4: JSONPath 斷言 - 存在性檢查
GET {{host}}/get
HTTP 200
[Asserts]
jsonpath "$.url" exists
jsonpath "$.headers" exists
jsonpath "$.nonexistent" not exists


# 測試 5: JSONPath 斷言 - 字串比較
GET {{host}}/get?message=hello-world
HTTP 200
[Asserts]
jsonpath "$.args.message" == "hello-world"
jsonpath "$.args.message" startsWith "hello"
jsonpath "$.args.message" endsWith "world"
jsonpath "$.args.message" contains "-"


# 測試 6: JSONPath 斷言 - 數值比較（在 JSON body 中）
POST {{host}}/anything
Content-Type: application/json
{
    "count": 100,
    "price": 29.99,
    "quantity": 5
}
HTTP 200
[Asserts]
jsonpath "$.json.count" == 100
jsonpath "$.json.price" == 29.99
jsonpath "$.json.quantity" >= 1
jsonpath "$.json.quantity" <= 10


# 測試 7: JSONPath 斷言 - 布林值
POST {{host}}/anything
Content-Type: application/json
{
    "enabled": true,
    "deleted": false
}
HTTP 200
[Asserts]
jsonpath "$.json.enabled" == true
jsonpath "$.json.deleted" == false


# 測試 8: JSONPath 斷言 - 陣列
POST {{host}}/anything
Content-Type: application/json
{
    "items": ["apple", "banana", "cherry"],
    "numbers": [1, 2, 3, 4, 5]
}
HTTP 200
[Asserts]
jsonpath "$.json.items" count == 3
jsonpath "$.json.numbers" count == 5
jsonpath "$.json.items[0]" == "apple"
jsonpath "$.json.numbers[4]" == 5


# 測試 9: Regex 斷言
GET {{host}}/uuid
HTTP 200
[Asserts]
# UUID 格式驗證
jsonpath "$.uuid" matches "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"


# 測試 10: Body 斷言
GET {{host}}/html
HTTP 200
[Asserts]
body contains "<html>"
body contains "</html>"


# 測試 11: 複合斷言
POST {{host}}/anything
Content-Type: application/json
{
    "user": {
        "id": 1,
        "name": "Test User",
        "roles": ["admin", "user"]
    }
}
HTTP 200
[Asserts]
status == 200
header "Content-Type" contains "application/json"
jsonpath "$.method" == "POST"
jsonpath "$.json.user.id" == 1
jsonpath "$.json.user.name" == "Test User"
jsonpath "$.json.user.roles" count == 2
jsonpath "$.json.user.roles[0]" == "admin"
