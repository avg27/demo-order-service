package io.github.avg27.demo.order;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;

/** 쿠폰은 선택 사항이에요. 없으면 할인액은 0원이에요. */
public record OrderRequest(@NotBlank String productId, @Min(1) int price, Coupon coupon) {
}
