quietly WaveActivateNextPane {} 0
onerror {resume}

add wave -divider {Input}
add wave -format Logic /tb_blink_post/clk

add wave -divider {Outputs}
add wave -format Literal -radix binary /tb_blink_post/led

add wave -divider {Gate-level DUT}
add wave -format Logic /tb_blink_post/dut/clk
add wave -format Logic /tb_blink_post/dut/locked

configure wave -namecolwidth 260
configure wave -valuecolwidth 100
wave zoom full
