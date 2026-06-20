# EP4CE10 双 LED 闪烁工程(Quartus II 18.1 + ModelSim 前后仿真 + Makefile)

这是 GPT-5.5(low)在无人工干预下完成本工程,除了这个README,全是AI做的.

---

## 结构

```
blink/
├── Makefile                    # 主构建脚本(全流程 target,共 213 行)
├── README.md                   # 本文件
├── blink.qpf                   # Quartus 工程文件(revision = blink)
├── blink.qsf                   # Quartus 设置:器件/源文件/引脚/EDA 仿真配置
├── blink.sdc                   # TimeQuest 时序约束(50 MHz + derive_pll_clocks)
│
├── rtl/                        # 设计源文件
│   ├── blink_top.v             # 顶层:PLL + 两路 LED 计数器
│   ├── pll_altpll.v            # altpll 硬核封装(原语例化,无 .qip)
│   └── blink_led.v             # 参数化 LED 闪烁计数器
│
├── sim/                        # 仿真
│   ├── compile.do              # 共用编译脚本(RTL + Altera 行为库)
│   ├── sim.do                  # RTL 前仿真 batch
│   ├── sim_gui.do              # RTL 前仿真 GUI
│   ├── sim_post.do             # 门级后仿真 batch(含 SDF 反标)
│   ├── sim_post_gui.do         # 门级后仿真 GUI(含 SDF 反标)
│   ├── wave.do                 # 前仿真波形窗口脚本
│   ├── wave_post.do            # 后仿真波形窗口脚本
│   ├── tb_blink.v              # RTL 前仿真 testbench(defparam 缩小 N)
│   └── tb_blink_post.v         # 门级后仿真 testbench(SDF 时序)
│
└── build/                      # 所有生成物集中区(make clean 可清空)
    ├── quartus/                # quartus_* 工具输出
    │   ├── blink.sof           # 下载文件(358 KB)
    │   ├── blink.fit.rpt       # 布线详细报告(137 KB)
    │   ├── blink.fit.summary   # 布线资源汇总
    │   ├── blink.sta.rpt/.summary  # 时序分析报告
    │   ├── blink.map.rpt/.summary  # 综合报告
    │   ├── blink.asm.rpt       # 汇编报告
    │   ├── blink.eda.rpt       # 网表生成报告
    │   ├── blink.pin           # 引脚分配结果
    │   ├── blink.flow.rpt      # 流程状态报告
    │   ├── blink.qpf/.qsf/.sdc # 工程副本(sed 改写过 rtl/ 路径)
    │   └── db/  incremental_db/  # Quartus 数据库
    │
    ├── simulation/modelsim/    # 门级网表(quartus_eda 生成)
    │   ├── blink.vo            # 综合网表副本
    │   ├── blink_8_1200mv_85c_slow.vo   # 85℃ slow 角网表
    │   ├── blink_8_1200mv_85c_v_slow.sdo  # 85℃ slow 角 SDF
    │   ├── blink_min_1200mv_0c_fast.vo   # fast 角网表
    │   ├── blink_min_1200mv_0c_v_fast.sdo  # fast 角 SDF
    │   ├── blink_8_1200mv_0c_slow.vo/.sdo  # 0℃ slow 角
    │   ├── blink_v.sdo         # 默认 SDF
    │   └── blink_modelsim.xrf  # ModelSim 交叉引用
    │
    ├── work/                   # ModelSim 编译库(vlib 产物)
    ├── sim/                    # 仿真波形输出
    │   ├── pre_sim.wlf  pre_sim.vcd    # 前仿真波形
    │   └── post_sim.wlf post_sim.vcd   # 后仿真波形(157 MB)
    └── tmp/                    # ModelSim 临时目录(TMP/TEMP,避免写到 C:\WINDOWS)
```

---

GPT-5.5(low) 在 6 个模型对比中完成度最高--综合,布线,时序,网表,前仿真,后仿真,SDF 反标,ModelSim GUI 全链路打通,且在 README 和代码注释中**主动标注了与

主要扣分项:Makefile target 命名不完全符合原始 spec 清单(缺 `synth`/`waves`/`open`/`program` 别名,只用 `syn`/`view`/`pgm` 等同义缩写),以及 `report` 不独立,PLL 用手写原语而非 IP Catalog.这两点在 spec 严格度评分下会被判 fail,但功能性完整度最高.