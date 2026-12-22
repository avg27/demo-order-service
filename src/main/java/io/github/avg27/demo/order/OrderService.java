package io.github.avg27.demo.order;

import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class OrderService {

    public OrderResponse place(OrderRequest request) {
        Coupon coupon = request.coupon();
        // v1.8.2에서 이 null 처리를 지우는 커밋이 데모 장애예요. (scripts/inject-bug.sh)
        int discount = coupon == null ? 0 : coupon.discount();
        int paid = Math.max(0, request.price() - discount);
        return new OrderResponse(UUID.randomUUID().toString(), request.price(), discount, paid);
    }
}
