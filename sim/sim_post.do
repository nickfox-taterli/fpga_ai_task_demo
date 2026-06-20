# sim_post.do -- batch gate-level post-fit simulation from any working directory

if {[info exists ::env(ROOTDIR)]} {
    set ROOT $::env(ROOTDIR)
} else {
    set ROOT [pwd]
}

set WORKDIR "$ROOT/build/work"
set NL "$ROOT/build/simulation/modelsim"
set SIMOUT "$ROOT/build/sim"
set TMPDIR "$ROOT/build/tmp"

if {![file exists $WORKDIR/_info]} { vlib $WORKDIR }
vmap work $WORKDIR

if {[info exists ::env(SIMLIB)]} {
    set QLIB $::env(SIMLIB)
} else {
    set QLIB C:/intelFPGA/18.1/quartus/eda/sim_lib
}

vlog -work work "$QLIB/altera_primitives.v"
vlog -work work "$QLIB/altera_mf.v"
vlog -work work "$QLIB/220model.v"
vlog -work work "$QLIB/cycloneive_atoms.v"

set vo_candidates [glob -nocomplain $NL/*85c*slow.vo]
set sdf_candidates [glob -nocomplain $NL/*85c*slow*.sdo]
if {[llength $vo_candidates] > 0 && [llength $sdf_candidates] > 0} {
    set VO [lindex $vo_candidates 0]
    set SDF [lindex $sdf_candidates 0]
} elseif {[file exists $NL/blink.vo] && [file exists $NL/blink_v.sdo]} {
    set VO $NL/blink.vo
    set SDF $NL/blink_v.sdo
} else {
    echo "ERROR: no matching .vo/.sdo pair under $NL. Run 'make netlist' first."
    return -code error "missing gate-level netlist or SDF"
}

set SDF_EXPECTED "$TMPDIR/[file tail $SDF]"
file copy -force $SDF $SDF_EXPECTED

echo "Using VO : $VO"
echo "Using SDF: $SDF"
echo "Local SDF copy for netlist self-annotation: $SDF_EXPECTED"

vlog -work work $VO
vlog -work work "$ROOT/sim/tb_blink_post.v"

file mkdir $SIMOUT
vsim -t ps -wlf "$SIMOUT/post_sim.wlf" -voptargs="+acc" \
     +transport_int_delays +transport_path_delays \
     -sdftyp /tb_blink_post/dut=$SDF \
     work.tb_blink_post

add wave -divider {Input}
add wave /tb_blink_post/clk
add wave -divider {LEDs}
add wave -radix binary /tb_blink_post/led

run 100000ns
