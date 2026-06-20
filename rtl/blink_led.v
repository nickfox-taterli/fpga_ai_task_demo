//============================================================================
// blink_led.v
//----------------------------------------------------------------------------
// 参数化闪烁计数器:计数到 N-1 后翻转 LED,产生 50% 占空比方波。
//   翻转频率 = clk / (2*N)
//   实际硬件:
//     LED0 接 100MHz,N=50_000_000 -> 翻转 1Hz -> 闪烁 1Hz
//     LED1 接  25MHz,N= 6_250_000 -> 翻转 2Hz -> 闪烁 2Hz
//   仿真时由 testbench 用 defparam 缩小 N,快速观察翻转。
// 高电平点亮(active high)。复位低有效。
//============================================================================
module blink_led #(
    parameter integer N = 32'd50_000_000   // 计数终值
)(
    input  wire clk,
    input  wire rst_n,     // 低有效;顶层用 PLL locked 作为复位源
    output reg  led
);
    reg [31:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 32'd0;
            led <= 1'b0;          // 复位期 LED 灭
        end else if (cnt == N - 1'b1) begin
            cnt <= 32'd0;
            led <= ~led;          // 周期翻转
        end else begin
            cnt <= cnt + 1'b1;
        end
    end
endmodule
