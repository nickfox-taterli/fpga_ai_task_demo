# sim_gui.do -- GUI RTL simulation from any working directory

if {[info exists ::env(ROOTDIR)]} {
    set ROOT $::env(ROOTDIR)
} else {
    set ROOT [pwd]
}

file mkdir "$ROOT/build/sim"

vsim -t ps -wlf "$ROOT/build/sim/pre_sim.wlf" -voptargs="+acc" work.tb_blink

quietly view wave
do "$ROOT/sim/wave.do"

run 20000ns
