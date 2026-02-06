# 過濾器測試
# 測試目的：驗證 Hurl 的過濾器功能

# 測試 1: count 過濾器 - 計算陣列長度
POST {{host}}/anything
Content-Type: application/json
{
    "tags": ["api", "testing", "hurl", "http"],
    "empty_array": []
}
HTTP 200
[Asserts]
jsonpath "$.json.tags" count == 4
jsonpath "$.json.empty_array" count == 0


# 測試 2: nth 過濾器 - 取得特定位置的元素
POST {{host}}/anything
Content-Type: application/json
{
    "items": ["first", "second", "third", "fourth"]
}
HTTP 200
[Asserts]
jsonpath "$.json.items" nth 0 == "first"
jsonpath "$.json.items" nth 1 == "second"
jsonpath "$.json.items" nth 3 == "fourth"


# 測試 3: regex 過濾器 - 使用正則表達式提取
GET {{host}}/uuid
HTTP 200
[Captures]
uuid_value: jsonpath "$.uuid"
[Asserts]
# 驗證 UUID 格式
variable "uuid_value" matches "^[0-9a-f-]{36}$"


# 測試 4: split 過濾器
GET {{host}}/response-headers?X-Tags=api,testing,hurl
HTTP 200
[Captures]
tags_header: header "X-Tags"
[Asserts]
variable "tags_header" split "," count == 3


# 測試 5: 字串過濾器
POST {{host}}/anything
Content-Type: application/json
{
    "message": "  Hello World  ",
    "code": "ABC123"
}
HTTP 200
[Asserts]
# 注意：Hurl 的字串過濾器功能較基本
jsonpath "$.json.code" matches "^[A-Z0-9]+$"


# 測試 6: 結合 capture 和 filter
GET {{host}}/get?data=value1,value2,value3
HTTP 200
[Captures]
data_param: jsonpath "$.args.data"
[Asserts]
variable "data_param" contains "value1"
variable "data_param" contains "value2"


# 測試 7: 使用 jsonpath 的進階選擇器
POST {{host}}/anything
Content-Type: application/json
{
    "users": [
        {"name": "Alice", "age": 30, "active": true},
        {"name": "Bob", "age": 25, "active": false},
        {"name": "Charlie", "age": 35, "active": true}
    ]
}
HTTP 200
[Asserts]
jsonpath "$.json.users" count == 3
jsonpath "$.json.users[0].name" == "Alice"
jsonpath "$.json.users[1].active" == false
jsonpath "$.json.users[2].age" == 35


# 測試 8: 字串長度檢查
POST {{host}}/anything
Content-Type: application/json
{
    "short": "hi",
    "long": "this is a longer string"
}
HTTP 200
[Captures]
short_str: jsonpath "$.json.short"
long_str: jsonpath "$.json.long"
[Asserts]
variable "short_str" matches "^.{2}$"
variable "long_str" matches "^.{23}$"


# 測試 9: 日期格式驗證
POST {{host}}/anything
Content-Type: application/json
{
    "date": "2024-01-15",
    "datetime": "2024-01-15T10:30:00Z"
}
HTTP 200
[Asserts]
jsonpath "$.json.date" matches "^\\d{4}-\\d{2}-\\d{2}$"
jsonpath "$.json.datetime" matches "^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"


# 測試 10: 複合過濾與驗證
POST {{host}}/anything
Content-Type: application/json
{
    "order": {
        "id": "ORD-2024-0001",
        "items": [
            {"sku": "SKU001", "qty": 2},
            {"sku": "SKU002", "qty": 1},
            {"sku": "SKU003", "qty": 5}
        ],
        "total": 299.99,
        "status": "pending"
    }
}
HTTP 200
[Asserts]
# 驗證 order ID 格式
jsonpath "$.json.order.id" matches "^ORD-\\d{4}-\\d{4}$"
# 驗證有 3 個 items
jsonpath "$.json.order.items" count == 3
# 驗證每個 item 的 SKU 格式
jsonpath "$.json.order.items[0].sku" matches "^SKU\\d{3}$"
jsonpath "$.json.order.items[1].sku" matches "^SKU\\d{3}$"
jsonpath "$.json.order.items[2].sku" matches "^SKU\\d{3}$"
# 驗證 total 是數字
jsonpath "$.json.order.total" >= 0
# 驗證 status
jsonpath "$.json.order.status" == "pending"
