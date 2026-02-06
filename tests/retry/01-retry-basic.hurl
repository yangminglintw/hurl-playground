# 基礎重試測試
# 測試目的：驗證 Hurl 的 retry 機制

# 測試 1: 成功請求（無需重試）
GET {{host}}/status/200
[Options]
retry: 3
HTTP 200


# 測試 2: 延遲回應測試
# httpbin /delay/{n} 會延遲 n 秒後回應
GET {{host}}/delay/1
[Options]
retry: 2
retry-interval: 500
HTTP 200


# 測試 3: 使用較長的超時設定
# 注意：這個測試驗證 Hurl 可以處理延遲回應
GET {{host}}/delay/2
[Options]
retry: 1
HTTP 200


# 測試 4: 狀態碼驗證搭配重試
# 即使狀態碼不如預期，重試機制應該運作
GET {{host}}/status/200
[Options]
retry: 3
retry-interval: 1000
HTTP 200
[Asserts]
status == 200
