//============================================================================
// blink_top.v
//----------------------------------------------------------------------------
// 顶层模块:
//   - 输入 50 MHz 时钟 (PIN_E1, PLL1 专用时钟输入脚)
//   - 用 PLL 硬核 (altpll) 产生 100 MHz / 25 MHz 两路时钟
//   - 两路 LED 分别挂在两路 PLL 输出上,以不同速率闪烁,高电平点亮
//       led[0] = PIN_A3 -> 100 MHz / N=50e6 -> ~1 Hz
//       led[1] = PIN_A4 ->  25 MHz / N=6.25e6 -> ~2 Hz
//   - 复位源 = PLL locked(未锁定期间 LED 保持灭,无需外部复位按键)
//============================================================================
module blink_top (
    input  wire        clk,        // 50 MHz, PIN_E1
    output wire [1:0]  led         // led[0]=PIN_A3, led[1]=PIN_A4, active high
);
    wire clk_100m;
    wire clk_25m;
    wire locked;

    // PLL 未锁定期间保持两路计数器在复位态
    wire rst_n = locked;

    pll_altpll u_pll (
        .clk_50m  ( clk ),
        .areset   ( 1'b0 ),
        .clk_100m ( clk_100m ),
        .clk_25m  ( clk_25m ),
        .locked   ( locked )
    );

    blink_led #(.N(32'd50_000_000)) u_led0 (   // 100 MHz -> 1 Hz 闪烁
        .clk   ( clk_100m ),
        .rst_n ( rst_n ),
        .led   ( led[0] )
    );

    blink_led #(.N(32'd 6_250_000)) u_led1 (   // 25 MHz -> 2 Hz 闪烁
        .clk   ( clk_25m ),
        .rst_n ( rst_n ),
        .led   ( led[1] )
    );
endmodule
