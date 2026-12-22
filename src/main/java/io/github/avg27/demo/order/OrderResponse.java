package io.github.avg27.demo.order;

public record OrderResponse(String orderId, int price, int discount, int paidAmount) {
}
