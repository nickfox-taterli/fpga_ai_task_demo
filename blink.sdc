# ============================================================
# blink.sdc -- 时序约束 (TimeQuest / Quartus STA)
# ============================================================

# 50 MHz 输入时钟 (PIN_E1),周期 20 ns
create_clock -name clk -period 20.000 [get_ports {clk}]

# 由 PLL 衍生出 c0=100MHz / c1=25MHz 的时钟约束
derive_pll_clocks

# 时钟不确定度(建立/保持裕量自动扣除)
derive_clock_uncertainty
