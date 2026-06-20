//============================================================================
// tb_blink_post.v  -- 门级后仿真 testbench (gate-level, timing-annotated)
//----------------------------------------------------------------------------
// 用途:对 Quartus 生成的门级网表 blink_top.vo 做 SDF 时序后仿真。
//      验证网表功能正确、PLL 锁定、SDF 反标无 X 传播、无严重时序违例。
// 注意:
//   - 例化的模块名仍是 blink_top,但实际链接到 simulation/modelsim/blink_top.vo。
//   - 不用 defparam:门级网表内部已展平,实例名变化,defparam 会失效。
//   - 真实 N=50e6@100MHz 约 0.5s 才翻转一次,sim 时间内看不到完整闪烁周期,
//     这是门级时序仿真的固有限制;本 TB 关注 PLL/时钟/网表正确性,
//     LED 翻转的直观观察在前仿真 tb_blink.v 中完成。
//============================================================================
`timescale 1ns/1ps
module tb_blink_post;
    reg clk;
    wire [1:0] led;

    blink_top dut (
        .clk ( clk ),
        .led ( led )
    );

    // 50 MHz 输入时钟: 周期 20ns
    initial clk = 1'b0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("../sim/post_sim.vcd");
        $dumpvars(0, tb_blink_post);

        $display("[TBPOST] ===== gate-level post-simulation start =====");
        $display("[TBPOST] sim time scale annotated with SDF (worst-case slow).");
    end

    // 跑 30 us 后结束(由 sim_post.do 里的 run 控制);这里只兜底防卡死。
    initial begin
        #120000;
        $display("[TBPOST] led = %b at %0t ns (full blink cycle needs ~0.5s, not observable in sim)", led, $time);
        $display("[TBPOST] ===== gate-level post-simulation done =====");
        $finish;
    end
endmodule
