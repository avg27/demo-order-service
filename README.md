# demo-order-service

장애 대응 데모의 **감시 대상** 주문 API예요. AI Worker가 이 저장소를 복제하고, 검증된 수정은 이 저장소에 Draft PR로 올라와요.

| 버전 | 상태 | 쿠폰 없는 주문 |
|---|---|---|
| v1.8.1 | 정상 (`main`) | HTTP 201 · 10,000원 |
| v1.8.2 | 데모 장애 (`demo/v1.8.2`) | HTTP 500 · NullPointerException |

## 실행

```bash
./gradlew bootRun
curl -X POST localhost:8080/orders -H 'Content-Type: application/json' \
  -d '{"productId":"P-1","price":10000}'
```

- 지표: `GET /actuator/prometheus`
- 장애 버전 만들기: `./scripts/inject-bug.sh`

## 예정

- 모의 결제 서버 (`mock-payment/`)
- 버전 태그 `v1.8.1`, `v1.8.2`와 GHCR 이미지
