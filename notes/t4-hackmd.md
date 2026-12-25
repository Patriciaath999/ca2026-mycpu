# CA2026 Lab 3 T4：五級管線 RISC-V 處理器（P76141542）

- Repository：<https://github.com/Patriciaath999/ca2026-mycpu>
- 預測與量測筆記：[notes/t4-q1.md](t4-q1.md)、[notes/t4-q2.md](t4-q2.md)、[notes/t4-q3.md](t4-q3.md)
- 測試紀錄來源：`build/rerun-all-20261221-0430/`、`build/rerun-quiz-20261223/`、`build/act4/run/mycpu-t4-*/summary.log`、`build/bench/t4.csv`

[TOC]

## 1. 測試紀錄

### `make test` 與 `make test-riscv-tests`

```text
[info] + rv32ui: 40 of 40 passed (Stall / Forward / EarlyBranch)
[info] + rv32um: 8 of 8 passed (Stall / Forward / EarlyBranch)
[info] Total number of tests run: 44
[info] Suites: completed 10, aborted 0
[info] Tests: succeeded 44, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

### `make act4`（三種 Hazard 處理版本＋Mutant 驗證）

| Target | ACT4 結果 | 備註 |
|---|---:|---|
| `mycpu-t4-stall` | **101 / 101 passed** | 0 failed |
| `mycpu-t4-forward` | **101 / 101 passed** | 0 failed |
| `mycpu-t4-earlybranch` | **101 / 101 passed** | 0 failed |
| `mycpu-t4-forward-no-flush` (mutant) | **0 / 101 passed** | 必須失敗（101 failed） |
| `mycpu-t4-forward-no-forward-mem` (mutant) | **0 / 101 passed** | 必須失敗（101 failed） |

### `make test-riscv-tests`

```text
[info] RiscvTestsSpec:
[info] The Stall pipeline
[info] - should pass every rv32ui, rv32um and t3mi test
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info]   + t3mi: 9 of 9 passed
[info] The Forward pipeline
[info] - should pass every rv32ui, rv32um and t3mi test
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info]   + t3mi: 9 of 9 passed
[info] The EarlyBranch pipeline
[info] - should pass every rv32ui, rv32um and t3mi test
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info]   + t3mi: 9 of 9 passed
[info] Total number of tests run: 3
[info] Suites: completed 1, aborted 0
[info] Tests: succeeded 3, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

### `make test-programs`（Forward）

```text
PASS add (exit 0, 1 lines, cycles=1046 instret=573)
PASS lw (exit 0, 1 lines, cycles=642 instret=358)
PASS beq (exit 0, 1 lines, cycles=377 instret=214)
PASS fibonacci (exit 0, 6 lines, cycles=2872588 instret=2552643)
PASS quicksort (exit 0, 2 lines, cycles=33717 instret=25609)
PASS sb (exit 0, 11 lines, cycles=18554 instret=10040)
PASS strings (exit 0, 9 lines, cycles=17118 instret=8573)
PASS muldiv (exit 0, 31 lines, cycles=210910 instret=92357)
PASS jit (exit 42, 1 lines, cycles=1247 instret=795)
PASS qrcode (exit 0, 132 lines, cycles=4807481 instret=3216210)
PASS dhrystone (exit 0, 17 lines, cycles=389505 instret=273127)
PASS duremark (exit 0, 7 lines, cycles=1298923 instret=941127)
PASS ecall (exit 0, 8 lines, cycles=6743 instret=4745)
PASS irqtrap (exit 0, 4 lines, cycles=43780 instret=31550)
PASS hazards (exit 0, 1 lines, cycles=699 instret=504)
PASS perf (exit 0, 4 lines, cycles=23452 instret=12912)
PASS quiz-arith (exit 0, 7 lines, cycles=4905981 instret=3349697)
PASS quiz-sine (exit 0, 5 lines, cycles=6408220 instret=4616698)
PASS quiz-nn (exit 0, 7 lines, cycles=5010164 instret=3622663)
PASS quiz-enc (exit 0, 11 lines, cycles=5621819 instret=4415223)
PASS t3q1 (exit 0, 4 lines, cycles=148857 instret=34549)
PASS t3q3 (exit 0, 4 lines, cycles=18675 instret=11113)
PASS t4q2 (exit 0, 0 lines, cycles=670 instret=444)
PASS t4q3 (exit 0, 0 lines, cycles=178 instret=71)
PASS t4q3-loop (exit 0, 0 lines, cycles=307 instret=136)
check-model (expected): PASS (25 programs, T4, rv32im_zicsr)
```

### `make check-rv32emu`（Forward；Stall 與 EarlyBranch 同樣 17/17 PASS）

```text
PASS add (exit 0, a0 0, 1 lines, cycles=1046 instret=573)
PASS lw (exit 0, a0 0, 1 lines, cycles=642 instret=358)
PASS beq (exit 0, a0 0, 1 lines, cycles=377 instret=214)
PASS fibonacci (exit 0, a0 0, 6 lines, cycles=2872588 instret=2552643)
PASS quicksort (exit 0, a0 0, 2 lines, cycles=33717 instret=25609)
PASS sb (exit 0, a0 0, 11 lines, cycles=18554 instret=10040)
PASS strings (exit 0, a0 0, 9 lines, cycles=17118 instret=8573)
PASS muldiv (exit 0, a0 0, 31 lines, cycles=210910 instret=92357)
PASS jit (exit 42, a0 42, 1 lines, cycles=1247 instret=795)
PASS qrcode (exit 0, a0 0, 132 lines, cycles=4807481 instret=3216210)
PASS dhrystone (exit 0, a0 0, 17 lines, cycles=389505 instret=273127)
PASS duremark (exit 0, a0 0, 7 lines, cycles=1298923 instret=941127)
PASS hazards (exit 0, a0 0, 1 lines, cycles=699 instret=504)
PASS quiz-arith (exit 0, a0 0, 7 lines, cycles=4905981 instret=3349697)
PASS quiz-sine (exit 0, a0 0, 5 lines, cycles=6408220 instret=4616698)
PASS quiz-nn (exit 0, a0 0, 7 lines, cycles=5010164 instret=3622663)
PASS quiz-enc (exit 0, a0 0, 11 lines, cycles=5621819 instret=4415223)
check-model (rv32emu): PASS (17 programs, T4, rv32im_zicsr)
```

### `make check-uart`

```text
PASS uart (console on the UART): 62 bytes echoed in order, cycles=16788 instret=11719
PASS uart (console on PUTC): 62 bytes echoed in order, cycles=12063 instret=8440
check-model (uart): PASS
```

### `make cosim-programs`（Forward）

```text
[info] PASS fibonacci: 2552643 records in 2872588 cycles (319945 without a record) agree with the golden model, exit 0
[info] PASS quicksort: 25609 records in 33717 cycles (8108 without a record) agree with the golden model, exit 0
[info] PASS sb: 10040 records in 18554 cycles (8514 without a record) agree with the golden model, exit 0
[info] PASS strings: 8573 records in 17118 cycles (8545 without a record) agree with the golden model, exit 0
[info] PASS muldiv: 92357 records in 210910 cycles (118553 without a record) agree with the golden model, exit 0
[info] PASS jit: 795 records in 1247 cycles (452 without a record) agree with the golden model, exit 42
[info] PASS qrcode: 3216210 records in 4807481 cycles (1591271 without a record) agree with the golden model, exit 0
[info] PASS dhrystone: 273127 records in 389505 cycles (116378 without a record) agree with the golden model, exit 0
[info] PASS duremark: 941127 records in 1298923 cycles (357796 without a record) agree with the golden model, exit 0
[info] PASS ecall: 4753 records in 6743 cycles (1990 without a record) agree with the golden model, exit 0
[info] PASS perf: 12912 records in 23452 cycles (10540 without a record) agree with the golden model, exit 0
[info] PASS irqtrap: 31558 records in 43780 cycles (12222 without a record) agree with the golden model, exit 0
[info] PASS quiz-arith: 3349697 records in 4905981 cycles (1556284 without a record) agree with the golden model, exit 0
[info] PASS quiz-sine: 4616698 records in 6408220 cycles (1791522 without a record) agree with the golden model, exit 0
[info] PASS quiz-nn: 3622663 records in 5010164 cycles (1387501 without a record) agree with the golden model, exit 0
[info] PASS quiz-enc: 4415223 records in 5621819 cycles (1206596 without a record) agree with the golden model, exit 0
```

### `make quiz` 與 `make quiz-score`

```text
t4-stall           82.4   base 7, best 8, correct 6
t4-forward         96.3   base 3, best 13, correct 5
t4-earlybranch     97.8   base 2, best 14, correct 5
```

## 2. 效能報告（`make bench` → `build/bench/t4.csv`，`rv32im_zicsr` 代表列）

| variant | benchmark | cycles | instret | CPI | score | `hpm1` (div) | `hpm4` (hazard) | `hpm5` (flush) | `hpm8` (other) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Stall | dhrystone | 449,539 | 243,020 | 1.850 | 633 DMIPS/MHz×1000 | 0 | 119,500 | 87,018 | 28 |
| Forward | dhrystone | 341,539 | 243,020 | 1.405 | 833 DMIPS/MHz×1000 | 0 | 11,500 | 87,018 | 28 |
| EarlyBranch | dhrystone | 321,538 | 243,020 | 1.323 | 885 DMIPS/MHz×1000 | 0 | 35,000 | 43,509 | 32 |
| Stall | duremark | 1,610,536 | 921,133 | 1.748 | 12418 DureMark/MHz×1000 | 0 | 405,503 | 284,066 | 52 |
| Forward | duremark | 1,264,259 | 921,133 | 1.373 | 15819 DureMark/MHz×1000 | 0 | 59,183 | 284,066 | 52 |
| EarlyBranch | duremark | 1,226,074 | 921,133 | 1.331 | 16312 DureMark/MHz×1000 | 0 | 163,009 | 142,033 | 60 |
| Stall | qrcode-table-Q | 1,690,946 | 825,486 | 2.048 | – | 133,824 | 514,196 | 217,412 | 34 |
| Forward | qrcode-table-Q | 1,232,968 | 825,486 | 1.494 | – | 133,824 | 56,218 | 217,412 | 34 |
| EarlyBranch | qrcode-table-Q | 1,207,806 | 825,486 | 1.463 | – | 133,824 | 139,760 | 108,706 | 35 |

Forward 將 Dhrystone 的 `hpm4` 從 `119,500` 大幅壓到 `11,500`；EarlyBranch 把 `hpm5` 減半（`87,018 → 43,509`），雖增加 ID 分支相依停頓（`hpm4: 11,500 → 35,000`），整體 CPI 仍降至 `1.323`。

## 3. Bootcamp 答案

使用 `build/bootcamp.patch` 中的 `Forward`、`PipelineFlush`、`Alu`、`BranchUnit`、`DecodeRows`、`LoadExtend`、`UartTx`，全部通過 `make check-bootcamp`。

## 4. 練習逐週期解說（兩題代表）

### 4.1 Exercise 4.2：`HazardUnit` 與 ID/EX Forwarding
- **設計重點**：依 `Variant` 區分停頓條件：`Stall` 在 EX 或 MEM 有寫回目標與 ID 來源衝突時皆停頓；`Forward` 僅對 EX 的 load-use 相依停頓 1 拍，其餘從 EX/MEM 或 MEM/WB 旁路到 EX；`EarlyBranch` 額外在 ID 解決分支，因此分支若相依於 EX 的 ALU/load 指令須停頓 1–2 拍。
- **逐週期行為（`mul a1,t1,t1; sw a1,4(t2)`）**：`Stall` 在 `c=69, 70` 對 `sw` 連停 2 拍直到 `mul` 到 WB；`Forward` 與 `EarlyBranch` 在 `sw` 進 EX 時由 MEM 的 `mul` 直接轉傳 `a1`，完全 0 stall。

**Retire log 節錄（`notes/PROGRAM/references/evidence/t4q2-Stall.log`）**：

```text
pc=80000058 inst=026305b3 next=8000005c rd=11 val=00000031 mem=- csr=- trap=- halt=0 mip=-
idle 2
pc=8000005c inst=00b3a223 next=80000060 rd=0 val=00000000 mem=w:80001c8c:4:00000031 csr=- trap=- halt=0 mip=-
```

**波形節錄（`t4q2-Stall.fst` vs `t4q2-Forward.fst`）**：

```text
[Stall]   c=69 ID=1:005c(sw) idSt=1 lu=1 EX=1:0058(mul) MEM=0:0058 WB=1:0000   # stall #1
[Stall]   c=70 ID=1:005c(sw) idSt=1 lu=1 EX=0:005c      MEM=1:0058 WB=0:0000   # stall #2
[Stall]   c=71 ID=1:005c(sw) idSt=0 lu=0 EX=0:005c      MEM=0:005c WB=1:0000   # mul WB -> sw released
[Forward] c=54 ID=1:005c(sw) idSt=0 lu=0 EX=1:0058(mul) MEM=1:0054 WB=1:0000   # 0 stall
[Forward] c=55 ID=1:0060     idSt=0 lu=0 EX=1:005c(sw)  MEM=1:0058 WB=1:0000   # MEM->EX forward a1
```

### 4.2 Exercise 4.4 & 4.8：CSR 序列化與 `Fetch` 任意延遲取指單元
- **設計重點**：CSR 指令（`csrr`/`csrw`）在 ID 等 EX/MEM 清空後發射，並在進入 EX 與 MEM 期間鎖住後續指令離開 ID，確保計數器讀取反映精確提交順序（每條產生 2 拍 `hpm8`）。`Fetch` 則以 `Queue(depth)`、`outstanding` 與 `dropping` 維持 `outstanding + queue.count < depth` 並在 `redirect` 後丟棄舊路徑回應。

**Retire log 節錄（`notes/PROGRAM/references/evidence/t4q3-forward.log`，連續 `csrr t0,minstret` 穩定每條 `idle 2`）**：

```text
pc=80000060 inst=b02022f3 next=80000064 rd=5 val=0000001b mem=- csr=- trap=- halt=0 mip=-
idle 2
pc=80000064 inst=b02022f3 next=80000068 rd=5 val=0000001c mem=- csr=- trap=- halt=0 mip=-
idle 2
pc=80000068 inst=b02022f3 next=8000006c rd=5 val=0000001d mem=- csr=- trap=- halt=0 mip=-
```

## 5. 報告問題摘要（詳見 `notes/t4-q{1,2,3}.md`）

| 問題 | 預測 commit | 量測 commit |
|---|---|---|
| T4 Q1 | `f009929` | `aab7037` |
| T4 Q2 | `f009929` | `aab7037` |
| T4 Q3 | `f009929` | `aab7037` |

- **Q1（[t4-q1.md](t4-q1.md)）**：`EarlyBranch`、`I_WAIT=3`、`D_WAIT=3` 跑 Dhrystone 實測 `hpm_cycles=681,114`、`hpm_instret=243,041`（CPI `2.802`）、`hpm7=289,509`（完全命中 `96,503×3`）、`hpm5=23,009`、`hpm6=90,527`。經 retire log 逐類拆解：`43,509` 次 redirect 中 `10,509 + 12,500 = 23,009` 次完整顯示 1 拍 FlushBubble 與 3 拍 I-wait（`69,027`），其餘 `17,500 + 3,000 = 20,500` 次因與舊 MEM D-wait 重疊而只露出 1 拍 I-wait（`20,500`），加上直線 `fetchDepth=4` 補水缺口 `1,000`，正好等於 `hpm6 = 90,527`。
- **Q2（[t4-q2.md](t4-q2.md)）**：`mul a1,t1,t1; sw a1,4(t2)` 100 圈實測整程式週期 Stall `1,092`、Forward `670`、EarlyBranch `662`（`instret=444`），loop `hpm4` 為 `400 / 0 / 100`，並已從 `.fst` 波形表逐拍驗證。
- **Q3（[t4-q3.md](t4-q3.md)）**：展開版 32 條連續 `csrr t0,minstret` 在三版本穩態 CPI 皆精確為 **3.00**（每條 2 拍 `hpm8`）；迴圈版（32 圈）整程式週期 Stall `385`、Forward `307`、EarlyBranch `332`（`instret=136`），EarlyBranch 因每圈 loop-head `csrr` 須額外等前一拍 taken branch 離開 MEM 而多出 `31` 拍 `hpm8`（`95` vs `64`）。
