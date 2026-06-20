//============================================================================
// pll_altpll.v
//----------------------------------------------------------------------------
// Cyclone IV E (EP4CE10F17C8) PLL 硬核封装,用 altpll 原语(megafunction
// primitive)方式例化,无需 MegaWizard/IP 生成 .qip。
//   inclk0 = 50 MHz (PIN_E1, PLL1 专用时钟脚)
//   c0     = 100 MHz  (clk0_multiply_by=2 / clk0_divide_by=1)
//   c1     =  25 MHz  (clk1_multiply_by=1 / clk1_divide_by=2)
//   locked = PLL 锁定指示
//
// 参数集已对照 Quartus 18.1 的 sim_lib/altera_mf.v(altpll 定义)核对,
// 既能被 Quartus 综合,也能被 altera_mf.v 行为模型仿真。
//============================================================================
module pll_altpll (
    input  wire clk_50m,
    input  wire areset,     // PLL 异步复位(顶层固定接 1'b0)
    output wire clk_100m,   // c0
    output wire clk_25m,    // c1
    output wire locked
);

    // altpll 的 inclk/clk 是向量端口:先声明 wire 再分线,
    // 避免输出端口接常量(ModelSim vsim-3053),也避免先引用后声明导致隐式 1 位线网冲突(vlog-2388)。
    wire [1:0] pll_inclk = {1'b0, clk_50m};   // bit0 = inclk0 = 50 MHz
    wire [5:0] pll_clk;                       // clk[0]=c0=100MHz, clk[1]=c1=25MHz
    assign clk_100m = pll_clk[0];
    assign clk_25m  = pll_clk[1];

    altpll #(
        .intended_device_family ("Cyclone IV E"),
        .operation_mode          ("NORMAL"),
        .pll_type                ("AUTO"),
        .compensate_clock        ("CLK0"),
        .switch_over_type        ("AUTO"),
        .switch_over_on_lossclk  ("OFF"),
        .switch_over_on_gated_lock("OFF"),
        .enable_switch_over_counter("OFF"),
        .switch_over_counter     (0),
        .primary_clock           ("inclk0"),
        .feedback_source         ("CLK0"),

        // ---- 输入时钟: 50 MHz -> 周期 20000 ps ----
        .inclk0_input_frequency  (20000),
        .inclk1_input_frequency  (0),

        .bandwidth_type          ("AUTO"),
        .bandwidth               (0),

        // ---- c0 = 100 MHz (x2 / 1) ----
        .clk0_multiply_by        (2),
        .clk0_divide_by          (1),
        .clk0_phase_shift        ("0"),
        .clk0_duty_cycle         (50),
        .clk0_use_even_counter_mode ("OFF"),
        .clk0_use_even_counter_value("OFF"),

        // ---- c1 = 25 MHz (x1 / 2) ----
        .clk1_multiply_by        (1),
        .clk1_divide_by          (2),
        .clk1_phase_shift        ("0"),
        .clk1_duty_cycle         (50),
        .clk1_use_even_counter_mode ("OFF"),
        .clk1_use_even_counter_value("OFF"),

        // ---- 端口使能 ----
        .port_inclk0             ("PORT_USED"),
        .port_inclk1             ("PORT_UNUSED"),
        .port_clk0               ("PORT_USED"),
        .port_clk1               ("PORT_USED"),
        .port_clk2               ("PORT_UNUSED"),
        .port_clk3               ("PORT_UNUSED"),
        .port_clk4               ("PORT_UNUSED"),
        .port_clk5               ("PORT_UNUSED"),
        .port_clkena0            ("PORT_UNUSED"),
        .port_clkena1            ("PORT_UNUSED"),
        .port_clkena2            ("PORT_UNUSED"),
        .port_clkena3            ("PORT_UNUSED"),
        .port_extclk0            ("PORT_UNUSED"),
        .port_extclk1            ("PORT_UNUSED"),
        .port_extclk2            ("PORT_UNUSED"),
        .port_extclk3            ("PORT_UNUSED"),
        .port_areset             ("PORT_USED"),
        .port_pfdena             ("PORT_UNUSED"),
        .port_locked             ("PORT_USED"),
        .port_clkswitch          ("PORT_UNUSED"),
        .port_fbin               ("PORT_UNUSED"),
        .port_fbout              ("PORT_UNUSED"),
        .port_clkbad0            ("PORT_UNUSED"),
        .port_clkbad1            ("PORT_UNUSED"),
        .port_activeclock        ("PORT_UNUSED"),
        .port_clkloss            ("PORT_UNUSED"),
        .port_scanclk            ("PORT_UNUSED"),
        .port_scandata           ("PORT_UNUSED"),
        .port_scandataout        ("PORT_UNUSED"),
        .port_scandone           ("PORT_UNUSED"),
        .port_sclkout0           ("PORT_UNUSED"),
        .port_sclkout1           ("PORT_UNUSED"),
        .port_enable0            ("PORT_UNUSED"),
        .port_enable1            ("PORT_UNUSED"),
        .port_configupdate       ("PORT_UNUSED"),
        .port_phasecounterselect ("PORT_UNUSED"),
        .port_phasedone          ("PORT_UNUSED"),
        .port_phasestep          ("PORT_UNUSED"),
        .port_phaseupdown        ("PORT_UNUSED"),
        .port_vcooverrange       ("PORT_UNUSED"),
        .port_vcounderrange      ("PORT_UNUSED"),
        .port_scanclkena         ("PORT_UNUSED"),
        .port_scanread           ("PORT_UNUSED"),
        .port_scanwrite          ("PORT_UNUSED"),
        .port_scanaclr           ("PORT_UNUSED")
    ) u_altpll (
        .inclk  ( pll_inclk ),   // inclk[1:0]: bit0 = inclk0 = 50 MHz
        .areset ( areset ),
        .clk    ( pll_clk ),     // clk[5:0]: clk0=c0=100MHz, clk1=c1=25MHz
        .locked ( locked )
    );
endmodule
