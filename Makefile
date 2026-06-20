# ============================================================
# Makefile -- Cyclone IV E (EP4CE10F17C8) 双 LED 闪烁工程
#   PLL 硬核(altpll 原语) + Makefile 全流程 + ModelSim 前后仿真
#
# 工具链(本机绝对路径):
#   Quartus 18.1  : C:/intelFPGA/18.1/quartus/bin64
#   ModelSim 2020 : C:/modeltech64_2020.4/win64
#   msys2 工具    : C:/msys64/usr/bin
#
# 目录规划:所有生成物统一进 build/ 子目录,工程根只留源码与工程文件。
#   build/quartus/      Quartus 报告/.sof/.pof/.pin/db/incremental_db 等
#   build/simulation/   门级网表 .vo/.sdo(quartus_eda 输出)
#   build/work/         ModelSim 编译库
#   build/sim/          .wlf/.vcd 波形文件
#   build/tmp/          ModelSim 临时目录(避免写到 C:\WINDOWS)
# ============================================================

# ---------- 工具与路径 ----------
QUARTUS_ROOT := C:/intelFPGA/18.1/quartus
QB           := $(QUARTUS_ROOT)/bin64
MSYS         := C:/msys64/usr/bin
MODELSIM     := C:/modeltech64_2020.4/win64
SIMLIB       := $(QUARTUS_ROOT)/eda/sim_lib

# ---------- License ----------
# 优先尊重外部环境;未设置时回退到本机常见路径,减少 PowerShell/MSYS2 间环境差异。
QUARTUS_LICENSE_FILE ?= $(firstword \
	$(wildcard C:/intelFPGA/license.dat) \
	$(wildcard C:/intelFPGA_lite/license.dat) \
	$(wildcard C:/flexlm/LICENSE.TXT))
LM_LICENSE_FILE ?= $(QUARTUS_LICENSE_FILE)
MGLS_LICENSE_FILE ?= $(firstword \
	$(wildcard C:/flexlm/LICENSE.TXT) \
	$(wildcard C:/intelFPGA/license.dat) \
	$(wildcard C:/intelFPGA_lite/license.dat))
export QUARTUS_LICENSE_FILE
export LM_LICENSE_FILE
export MGLS_LICENSE_FILE

QMAP := $(QB)/quartus_map.exe
QFIT := $(QB)/quartus_fit.exe
QASM := $(QB)/quartus_asm.exe
QSTA := $(QB)/quartus_sta.exe
QEDA := $(QB)/quartus_eda.exe
QPGM := $(QB)/quartus_pgm.exe
JTAG := $(QB)/jtagconfig.exe

VSIM     := $(MODELSIM)/vsim.exe
MODELEXE := $(MODELSIM)/modelsim.exe
RM       := $(MSYS)/rm.exe
CP       := $(MSYS)/cp.exe
MKDIR    := $(MSYS)/mkdir.exe
SED      := $(MSYS)/sed.exe
POWERSHELL := powershell.exe

# ---------- 工程参数 ----------
REV   := blink
TOP   := blink_top
BUILD := build
# Quartus 工作目录(在此运行 quartus_*,产物集中于此)
QDIR  := $(BUILD)/quartus
SOF   := $(QDIR)/$(REV).sof
# .wlf/.vcd 波形输出目录;ModelSim 临时目录(绝对路径,避免写到 C:\WINDOWS)
MSIM_OUT := $(BUILD)/sim
MSIM_TMP := $(CURDIR)/$(BUILD)/tmp

# 让 do 脚本能读到仿真库路径;让 recipe 内 grep/cat/sed 等可用
export SIMLIB
export PATH := $(MSYS):$(PATH)
export ROOTDIR := $(CURDIR)

# 默认显示帮助(避免误触长流程)
.DEFAULT_GOAL := help

# ============================================================
# Targets
# ============================================================
.PHONY: help all build prep envcheck syn fit asm sta netlist report sim sim_pre sim_post view view_post wave jtag pgm download clean

help:
	@echo "============================================================"
	@echo " blink -- EP4CE10F17C8 PLL 双 LED 闪烁工程"
	@echo "============================================================"
	@echo " 综合布线类:"
	@echo "   make build      = syn + fit + asm + sta + netlist (完整流程)"
	@echo "   make syn        = 分析与综合 (quartus_map)"
	@echo "   make fit        = 布局布线 (quartus_fit, 依赖 syn)"
	@echo "   make asm        = 生成 .sof/.pof (quartus_asm, 依赖 fit)"
	@echo "   make sta        = 时序分析 (quartus_sta, 依赖 fit)"
	@echo "   make netlist    = 生成门级网表 .vo + .sdo (quartus_eda, 依赖 fit)"
	@echo "   make report     = 打印资源/时序汇报 (先 make build)"
	@echo " 仿真类:"
	@echo "   make sim        = RTL 前仿真 (ModelSim batch, 产 .wlf/.vcd)"
	@echo "   make sim_post   = 门级后仿真 (SDF 时序, 依赖 netlist)"
	@echo "   make view       = 启动 ModelSim GUI 看 前仿真 波形"
	@echo "   make view_post  = 启动 ModelSim GUI 看 后仿真 波形"
	@echo " 下板类:"
	@echo "   make jtag       = 扫描 JTAG 链上器件"
	@echo "   make pgm        = 下载 .sof 到板 (依赖 asm)"
	@echo " 其他:"
	@echo "   make clean      = 清除所有生成物(build/ 等)"
	@echo "============================================================"

# ---------- build 目录准备:把 qsf/qpf/sdc 复制进 build/quartus,
#             并把 qsf 里的 rtl/ 改写为 ../rtl/(因为 quartus 在子目录运行)----------
prep:
	@$(MKDIR) -p $(QDIR) $(BUILD)/simulation/modelsim $(MSIM_OUT) $(BUILD)/tmp $(BUILD)/work
	@$(CP) $(REV).qpf $(QDIR)/$(REV).qpf
	@$(CP) blink.sdc $(QDIR)/blink.sdc
	@$(SED) 's|rtl/|../../rtl/|g' $(REV).qsf > $(QDIR)/$(REV).qsf

envcheck:
	@echo "==== Environment Check ===="
	@echo "QUARTUS_ROOT         = $(QUARTUS_ROOT)"
	@echo "MODELSIM             = $(MODELSIM)"
	@echo "SIMLIB               = $(SIMLIB)"
	@echo "QUARTUS_LICENSE_FILE = $(QUARTUS_LICENSE_FILE)"
	@echo "LM_LICENSE_FILE      = $(LM_LICENSE_FILE)"
	@echo "MGLS_LICENSE_FILE    = $(MGLS_LICENSE_FILE)"
	@test -x "$(QMAP)" || { echo "Error: quartus_map.exe not found: $(QMAP)"; exit 2; }
	@test -x "$(VSIM)" || { echo "Error: vsim.exe not found: $(VSIM)"; exit 2; }
	@test -n "$(QUARTUS_LICENSE_FILE)" || { echo "Error: Quartus license file is not configured."; exit 2; }
	@test -f "$(QUARTUS_LICENSE_FILE)" || { echo "Error: Quartus license file not found: $(QUARTUS_LICENSE_FILE)"; exit 2; }
	@echo "Environment check passed."

# ---------- 综合布线(均在 build/quartus 内运行,产物不污染工程根)----------
all: syn fit asm sta netlist
	@echo "==== 完整流程结束,SOF: $(SOF) ===="

build: all

syn: envcheck prep
	@test -n "$(QUARTUS_LICENSE_FILE)" || { \
		echo "Error: Quartus license file is not configured."; \
		echo "Set QUARTUS_LICENSE_FILE or LM_LICENSE_FILE, e.g.:"; \
		echo "  export QUARTUS_LICENSE_FILE=C:/intelFPGA/license.dat"; \
		exit 2; \
	}
	cd $(QDIR) && $(QMAP) --read_settings_files=on --write_settings_files=off $(REV)

fit: syn
	cd $(QDIR) && $(QFIT) $(REV)

asm: fit
	cd $(QDIR) && $(QASM) $(REV)

sta: fit
	cd $(QDIR) && $(QSTA) $(REV)

netlist: fit
	cd $(QDIR) && $(QEDA) --simulation --tool=modelsim --format=verilog \
		--output_directory ../simulation/modelsim $(REV)

# ---------- 资源汇报(即时读取已有报告,先 make build)----------
report:
	@if [ ! -f $(QDIR)/$(REV).fit.summary ]; then echo "请先运行: make build"; exit 1; fi
	@echo ""
	@echo "=================== 资源汇报 (RESOURCE REPORT) ==================="
	@echo "--- Flow Status ---"
	-@grep -E "Flow Status|Quartus (Prime|II)" $(QDIR)/$(REV).flow.rpt 2>/dev/null | head -3
	@echo "--- Fitter 资源 ($(REV).fit.summary) ---"
	-@cat $(QDIR)/$(REV).fit.summary 2>/dev/null
	@echo ""
	@echo "--- Timing ($(REV).sta.summary) ---"
	-@cat $(QDIR)/$(REV).sta.summary 2>/dev/null
	@echo ""
	@echo "--- PLL 使用情况 ---"
	-@grep -iE "PLL" $(QDIR)/$(REV).fit.rpt 2>/dev/null | head -5
	@echo "=================================================================="

# ---------- 仿真 ----------
sim sim_pre:
	@$(MKDIR) -p $(MSIM_OUT) $(BUILD)/work $(BUILD)/tmp
	cd $(BUILD)/tmp && TMP=$(MSIM_TMP) TEMP=$(MSIM_TMP) $(VSIM) -c -do "do ../../sim/compile.do; do ../../sim/sim.do; quit -f"
	@echo "==== RTL 前仿真完成: $(MSIM_OUT)/pre_sim.wlf, $(MSIM_OUT)/pre_sim.vcd ===="

sim_post: netlist
	@$(MKDIR) -p $(MSIM_OUT) $(BUILD)/work $(BUILD)/tmp
	cd $(BUILD)/tmp && TMP=$(MSIM_TMP) TEMP=$(MSIM_TMP) $(VSIM) -c -do "do ../../sim/sim_post.do; quit -f"
	@echo "==== 门级后仿真完成: $(MSIM_OUT)/post_sim.wlf, $(MSIM_OUT)/post_sim.vcd ===="

# ---------- 启动 ModelSim 看波形 ----------
view wave:
	@$(MKDIR) -p $(MSIM_OUT) $(BUILD)/work $(BUILD)/tmp
	cd $(BUILD)/tmp && TMP=$(MSIM_TMP) TEMP=$(MSIM_TMP) $(MODELEXE) -do "do ../../sim/compile.do; do ../../sim/sim_gui.do"
	@echo "==== ModelSim GUI 已启动(前仿真波形) ===="

view_post: netlist
	@$(MKDIR) -p $(MSIM_OUT) $(BUILD)/work $(BUILD)/tmp
	cd $(BUILD)/tmp && TMP=$(MSIM_TMP) TEMP=$(MSIM_TMP) $(MODELEXE) -do "do ../../sim/sim_post_gui.do"
	@echo "(门级后仿真通常用 'make sim_post' 跑 batch 查看日志)"

# ---------- JTAG / 下载 ----------
jtag:
	$(JTAG)

pgm download: asm
	@echo "==== 下载 $(SOF) 到器件 @JTAG index 1 ===="
	$(QPGM) -m jtag -o "p;$(SOF)@1"

# ---------- 清理 ----------
clean:
	-$(RM) -rf $(BUILD) db incremental_db work simulation output
	-@$(POWERSHELL) -NoProfile -Command 'foreach($$p in @("$(BUILD)","db","incremental_db","work","simulation","output")){ if(Test-Path $$p){ Remove-Item -LiteralPath $$p -Recurse -Force -ErrorAction SilentlyContinue } }'
	-$(RM) -f *.qws *.jdi *.smsg *.cdf *.sld
	-$(RM) -f $(REV).sof $(REV).pof $(REV).rbf
	-$(RM) -f $(REV).*.rpt $(REV).*.summary $(REV).pin $(REV).*.smsg
	-$(RM) -f *.vo *.sdo
	-$(RM) -f modelsim.ini transcript
	-@$(POWERSHELL) -NoProfile -Command 'foreach($$p in @("modelsim.ini","transcript")){ if(Test-Path $$p){ Remove-Item -LiteralPath $$p -Force -ErrorAction SilentlyContinue } }'
	-@$(POWERSHELL) -NoProfile -Command '$$left = @("$(BUILD)","db","incremental_db","work","simulation","output") | Where-Object { Test-Path $$_ }; if($$left.Count -gt 0){ Write-Host ("Warning: some generated paths are still locked: " + ($$left -join ", ")) }'
	@echo "==== 已清理生成物(工程根保持干净)===="
