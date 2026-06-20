# compile.do -- compile RTL simulation sources from any working directory

if {[info exists ::env(ROOTDIR)]} {
    set ROOT $::env(ROOTDIR)
} else {
    set ROOT [pwd]
}

set WORKDIR "$ROOT/build/work"

if {![file exists $WORKDIR/_info]} { vlib $WORKDIR }
vmap work $WORKDIR

if {[info exists ::env(SIMLIB)]} {
    set QLIB $::env(SIMLIB)
} else {
    set QLIB C:/intelFPGA/18.1/quartus/eda/sim_lib
}

vlog -work work "$QLIB/altera_mf.v"
vlog -work work "$QLIB/altera_primitives.v"

vlog -work work "$ROOT/rtl/blink_led.v"
vlog -work work "$ROOT/rtl/pll_altpll.v"
vlog -work work "$ROOT/rtl/blink_top.v"
vlog -work work "$ROOT/sim/tb_blink.v"
