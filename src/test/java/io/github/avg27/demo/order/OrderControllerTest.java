package io.github.avg27.demo.order;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(OrderController.class)
@Import(OrderService.class)
class OrderControllerTest {

    @Autowired
    MockMvc mockMvc;

    @Test
    void 쿠폰_없는_주문은_10000원을_결제한다() throws Exception {
        mockMvc.perform(post("/orders").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"productId\":\"P-1\",\"price\":10000}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.paidAmount").value(10000));
    }

    @Test
    void 천원_쿠폰을_쓰면_9000원을_결제한다() throws Exception {
        mockMvc.perform(post("/orders").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"productId\":\"P-1\",\"price\":10000,\"coupon\":{\"code\":\"C1000\",\"discount\":1000}}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.paidAmount").value(9000));
    }
}
