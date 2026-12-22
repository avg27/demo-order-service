#!/usr/bin/env bash
# 데모 장애(v1.8.2)를 만들어요: 쿠폰 null 처리를 지워 쿠폰 없는 주문에서 NPE가 나게 해요.
# 사용: ./scripts/inject-bug.sh  → 새 브랜치 demo/v1.8.2 에 커밋
set -euo pipefail
FILE=src/main/java/io/github/avg27/demo/order/OrderService.java
git switch -c demo/v1.8.2
sed -i 's/int discount = coupon == null ? 0 : coupon.discount();/int discount = coupon.discount();/' "$FILE"
sed -i 's/^version = "1.8.1"/version = "1.8.2"/' build.gradle.kts
git commit -am "feat: 쿠폰 할인 계산 단순화 (데모 장애 v1.8.2)"
echo "demo/v1.8.2 브랜치에 장애 버전을 만들었어요."
