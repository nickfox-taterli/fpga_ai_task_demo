//============================================================================
// tb_blink.v  -- RTL 前仿真 testbench
//----------------------------------------------------------------------------
// 用途:验证 PLL 行为模型(altera_mf.v 的 altpll)输出 100M/25M 时钟,
//      并在缩小计数终值后快速观察两路 LED 翻转。
// 注意:此 TB 仅用于 RTL 前仿真。门级后仿真请用 tb_blink_post.v
//      (门级网表已展平,defparam 指向内部实例会失效)。
//============================================================================
`timescale 1ns/1ps
module tb_blink;
    reg clk;
    wire [1:0] led;

    blink_top dut (
        .clk ( clk ),
        .led ( led )
    );

    // 50 MHz 输入时钟: 周期 20ns
    initial clk = 1'b0;
    always #10 clk = ~clk;

    // ---- 仿真期缩小计数终值,快速看到翻转 ----
    // 硬件上是 50e6 / 6.25e6,这里压到很小,几分钟内即可看到多次翻转。
    defparam dut.u_led0.N = 5;      // 100MHz: 每 5 拍翻转 -> 10MHz 翻转信号
    defparam dut.u_led1.N = 10;     // 25MHz : 每 10 拍翻转

    // ---- 计数器:统计两路 LED 翻转次数,供报告 ----
    integer t0 = 0, t1 = 0;
    reg [1:0] led_prev;
    initial led_prev = 2'b00;
    always @(led) begin
        if (led[0] !== led_prev[0]) t0 = t0 + 1;
        if (led[1] !== led_prev[1]) t1 = t1 + 1;
        led_prev = led;
    end

    // 监控 PLL 锁定
    initial begin
        @(posedge dut.locked);
        $display("[TB] PLL locked at %0t ns", $time);
    end

    initial begin
        // VCD 波形(供 Makefile 汇总 + 外部查看)
        $dumpfile("../sim/pre_sim.vcd");
        $dumpvars(0, tb_blink);

        $display("[TB] ===== RTL pre-simulation start =====");
        #20000;   // 20 us
        $display("[TB] ----- LED toggle summary (shrunk N) -----");
        $display("[TB] led[0] (100MHz, N=5)   toggles = %0d", t0);
        $display("[TB] led[1] (25MHz,  N=10)  toggles = %0d", t1);
        if (t0 > 0 && t1 > 0)
            $display("[TB] RESULT: PASS - both LEDs toggled.");
        else
            $display("[TB] RESULT: FAIL - some LED never toggled.");
        $display("[TB] ===== RTL pre-simulation done =====");
        $finish;
    end
endmodule
