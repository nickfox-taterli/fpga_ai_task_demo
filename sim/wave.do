# ============================================================
# wave.do -- RTL 前仿真波形显示命令(vsim 加载 tb_blink 后 source)
# ============================================================
quietly WaveActivateNextPane {} 0
onerror {resume}

add wave -divider {Input clock (50MHz)}
add wave -format Logic /tb_blink/clk

add wave -divider {Top-level DUT}
add wave -format Literal -radix binary /tb_blink/led
add wave -format Logic /tb_blink/dut/clk
add wave -format Logic /tb_blink/dut/rst_n
add wave -format Logic /tb_blink/dut/locked

add wave -divider {PLL outputs}
add wave -format Logic /tb_blink/dut/clk_100m
add wave -format Logic /tb_blink/dut/clk_25m
add wave -format Logic /tb_blink/dut/u_pll/clk_50m
add wave -format Logic /tb_blink/dut/u_pll/areset
add wave -format Logic /tb_blink/dut/u_pll/locked
add wave -format Literal -radix binary /tb_blink/dut/u_pll/pll_inclk
add wave -format Literal -radix binary /tb_blink/dut/u_pll/pll_clk

add wave -divider {LED outputs (active high)}
add wave -format Logic /tb_blink/dut/u_led0/clk
add wave -format Logic /tb_blink/dut/u_led0/rst_n
add wave -format Logic /tb_blink/dut/u_led0/led
add wave -format Logic /tb_blink/dut/u_led1/clk
add wave -format Logic /tb_blink/dut/u_led1/rst_n
add wave -format Logic /tb_blink/dut/u_led1/led

configure wave -namecolwidth 240
configure wave -valuecolwidth 80
wave zoom full
