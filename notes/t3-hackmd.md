# CA2026 Lab 3 T3：Machine-Mode CSR、中斷例外與效能計數器（P76141542）

- Repository：<https://github.com/Patriciaath999/ca2026-mycpu>
- 預測與量測筆記：[notes/t3-q1.md](t3-q1.md)、[notes/t3-q2.md](t3-q2.md)、[notes/t3-q3.md](t3-q3.md)
- 測試紀錄來源：`build/rerun-all-20261221-0430/`、`build/rerun-quiz-20261223/`、`build/act4/run/mycpu-t3/summary.log`、`build/bench/t3.csv`

[TOC]

## 1. 測試紀錄

### `make test` 與 `make test-riscv-tests`

```text
[info] + rv32ui: 40 of 40 passed
[info] + rv32um: 8 of 8 passed
[info] Total number of tests run: 141
[info] Suites: completed 20, aborted 0
[info] Tests: succeeded 141, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

- 含 `t3mi-*` 特權指令／中斷測試與各項 mutant 檢查全部通過。

### `make act4`（RISC-V Architecture Tests, Sail reference）

- `build/act4/run/mycpu-t3/summary.log`：**101 / 101 passed（0 failed）**，涵蓋 `rv32i`、`M`、`Zicsr`、`Zicntr`、`Zihpm`、`Zifencei`、`Zmmul` 與特權例外套件。

### `make test-riscv-tests`

```text
[info] RiscvTestsSpec:
[info] The T3 core
[info] - should pass every rv32ui, rv32um and t3mi test
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info]   + t3mi: 9 of 9 passed
[info] Total number of tests run: 1
[info] Suites: completed 1, aborted 0
[info] Tests: succeeded 1, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

### `make test-programs`

```text
PASS add (exit 0, 1 lines, cycles=573 instret=573)
PASS lw (exit 0, 1 lines, cycles=358 instret=358)
PASS beq (exit 0, 1 lines, cycles=214 instret=214)
PASS fibonacci (exit 0, 6 lines, cycles=2552643 instret=2552643)
PASS quicksort (exit 0, 2 lines, cycles=26153 instret=25609)
PASS sb (exit 0, 11 lines, cycles=14664 instret=10040)
PASS strings (exit 0, 9 lines, cycles=13605 instret=8573)
PASS muldiv (exit 0, 31 lines, cycles=176923 instret=92357)
PASS jit (exit 42, 1 lines, cycles=795 instret=795)
PASS qrcode (exit 0, 132 lines, cycles=3722192 instret=3215286)
PASS dhrystone (exit 0, 17 lines, cycles=276147 instret=272951)
PASS duremark (exit 0, 7 lines, cycles=945691 instret=940863)
PASS ecall (exit 0, 8 lines, cycles=4889 instret=4745)
PASS irqtrap (exit 0, 4 lines, cycles=35528 instret=31550)
PASS perf (exit 0, 4 lines, cycles=17028 instret=12846)
PASS quiz-arith (exit 0, 7 lines, cycles=3629835 instret=3349675)
PASS quiz-sine (exit 0, 5 lines, cycles=4619826 instret=4616698)
PASS quiz-nn (exit 0, 7 lines, cycles=3630687 instret=3622663)
PASS quiz-enc (exit 0, 11 lines, cycles=4418963 instret=4415223)
PASS t3q1 (exit 0, 4 lines, cycles=140634 instret=34549)
PASS t3q3 (exit 0, 4 lines, cycles=12927 instret=11091)
check-model (expected): PASS (21 programs, T3, rv32im_zicsr)
```

### `make check-rv32emu`

```text
PASS add (exit 0, a0 0, 1 lines, cycles=573 instret=573)
PASS lw (exit 0, a0 0, 1 lines, cycles=358 instret=358)
PASS beq (exit 0, a0 0, 1 lines, cycles=214 instret=214)
PASS fibonacci (exit 0, a0 0, 6 lines, cycles=2552643 instret=2552643)
PASS quicksort (exit 0, a0 0, 2 lines, cycles=26153 instret=25609)
PASS sb (exit 0, a0 0, 11 lines, cycles=14664 instret=10040)
PASS strings (exit 0, a0 0, 9 lines, cycles=13605 instret=8573)
PASS muldiv (exit 0, a0 0, 31 lines, cycles=176923 instret=92357)
PASS jit (exit 42, a0 42, 1 lines, cycles=795 instret=795)
PASS qrcode (exit 0, a0 0, 132 lines, cycles=3722192 instret=3215286)
PASS dhrystone (exit 0, a0 0, 17 lines, cycles=276147 instret=272951)
PASS duremark (exit 0, a0 0, 7 lines, cycles=945691 instret=940863)
PASS quiz-arith (exit 0, a0 0, 7 lines, cycles=3629835 instret=3349675)
PASS quiz-sine (exit 0, a0 0, 5 lines, cycles=4619826 instret=4616698)
PASS quiz-nn (exit 0, a0 0, 7 lines, cycles=3630687 instret=3622663)
PASS quiz-enc (exit 0, a0 0, 11 lines, cycles=4418963 instret=4415223)
check-model (rv32emu): PASS (16 programs, T3, rv32im_zicsr)
```

### `make check-uart`

```text
PASS uart (console on the UART): 62 bytes echoed in order, cycles=16734 instret=16598
PASS uart (console on PUTC): 62 bytes echoed in order, cycles=11771 instret=11635
check-model (uart): PASS
```

### `make cosim-programs`

```text
[info] PASS quicksort: 25609 records in 26153 cycles (544 without a record) agree with the golden model, exit 0
[info] PASS sb: 10040 records in 14664 cycles (4624 without a record) agree with the golden model, exit 0
[info] PASS strings: 8573 records in 13605 cycles (5032 without a record) agree with the golden model, exit 0
[info] PASS muldiv: 92357 records in 176923 cycles (84566 without a record) agree with the golden model, exit 0
[info] PASS qrcode: 3215286 records in 3722192 cycles (506906 without a record) agree with the golden model, exit 0
[info] PASS dhrystone: 272951 records in 276147 cycles (3196 without a record) agree with the golden model, exit 0
[info] PASS duremark: 940863 records in 945691 cycles (4828 without a record) agree with the golden model, exit 0
[info] PASS ecall: 4753 records in 4889 cycles (136 without a record) agree with the golden model, exit 0
[info] PASS perf: 12846 records in 17028 cycles (4182 without a record) agree with the golden model, exit 0
[info] PASS irqtrap: 31558 records in 35528 cycles (3970 without a record) agree with the golden model, exit 0
[info] PASS quiz-arith: 3349675 records in 3629835 cycles (280160 without a record) agree with the golden model, exit 0
[info] PASS quiz-sine: 4616698 records in 4619826 cycles (3128 without a record) agree with the golden model, exit 0
[info] PASS quiz-nn: 3622663 records in 3630687 cycles (8024 without a record) agree with the golden model, exit 0
[info] PASS quiz-enc: 4415223 records in 4418963 cycles (3740 without a record) agree with the golden model, exit 0
[info] PASS fibonacci: 2552643 records in 2552643 cycles (0 without a record) agree with the golden model, exit 0
[info] PASS jit: 795 records in 795 cycles (0 without a record) agree with the golden model, exit 42
```

### `make quiz`

```text
quiz on task 3 (model t3)
quiz score on task 3: 100.0 / 100
```

## 2. 效能報告（`make bench` → `build/bench/t3.csv`）

| variant | arch | benchmark | cycles | instret | CPI | score | `hpm1` (div) | `hpm4–hpm8` |
|---|---|---|---:|---:|---:|---:|---:|---:|
| div34 | rv32i_zicsr | dhrystone | 244,521 | 244,520 | 1.000 | 1163 DMIPS/MHz×1000 | 0 | 0 |
| div34 | rv32i_zicsr | duremark | 1,909,733 | 1,909,832 | 1.000 | 10472 DureMark/MHz×1000 | 0 | 0 |
| div34 | rv32im_zicsr | dhrystone | 243,021 | 243,020 | 1.000 | 1170 DMIPS/MHz×1000 | 0 | 0 |
| div34 | rv32im_zicsr | duremark | 921,034 | 921,133 | 1.000 | 21714 DureMark/MHz×1000 | 0 | 0 |
| div34 | rv32im_zicsr | qrcode-table-L | 722,304 | 630,122 | 1.146 | – | 92,174 | 0 |
| div34 | rv32im_zicsr | qrcode-table-M | 730,272 | 637,716 | 1.145 | – | 92,548 | 0 |
| div34 | rv32im_zicsr | qrcode-table-Q | 959,318 | 825,486 | 1.162 | – | 133,824 | 0 |
| div34 | rv32im_zicsr | qrcode-table-H | 1,200,142 | 1,023,198 | 1.173 | – | 176,936 | 0 |
| div66 | rv32im_zicsr | qrcode-table-Q | 1,085,270 | 825,486 | 1.315 | – | 259,776 | 0 |
| div66 | rv32im_zicsr | qrcode-table-H | 1,366,670 | 1,023,198 | 1.336 | – | 343,464 | 0 |

每一列皆精確滿足週期分割恆等式 `hpm_cycles - hpm_instret = hpm1 + hpm4 + hpm5 + hpm6 + hpm7 + hpm8`；在非管線核心上所有非退休週期皆來自 `hpm1`（除法器忙碌）。

## 3. Bootcamp 答案

沿用 `build/bootcamp.patch`（Module 5 全部 7 個檔案，已通過 `make check-bootcamp`）。

## 4. 練習逐週期解說（兩題代表）

### 4.1 Exercise 3.6 & 3.9：`Clint` 計時器中斷與指令邊界觸發
- **設計重點**：`Clint` 維護 64-bit `mtime` 與 `mtimecmp`（透過 prescaler 每 `TICK_DIVISOR` 拍加 1），當 `mtime >= mtimecmp` 時拉高 `mtip`。CPU 在 `mstatus.MIE && mie.MTIE && mip.MTIP` 同時為真時於指令邊界取中斷。
- **逐週期行為（以 Q1 的第 1 次中斷為例）**：
  - **Cycle `64`**：寫入 `mtimecmp = 1554`。
  - **Cycle `1536`～`1553`（18 拍）**：`divu`（`0x8000023c`）在除法器內迭代。
  - **Cycle `1554`**：`mtime` 到達 `1554`，`mip.MTIP` 拉高；CPU 拉高 `divider.io.kill` 放棄未完成除法、記錄 `mepc = 0x8000023c`、`mcause = 0x80000007`、`mstatus.MPIE = mstatus.MIE`、`mstatus.MIE = 0`，於單一非退休 trap cycle 跳轉至 `mtvec`。`mret` 返回後 `divu` 從頭重跑 34 拍。

**Retire log 節錄（`build/t3q1.log`，第 1 次計時器中斷打斷進行中的 `divu`）**：

```text
pc=80000238 inst=010787b3 next=8000023c rd=15 val=1f7301bf mem=- csr=- trap=- halt=0 mip=-
idle 18
pc=8000023c inst=00000000 next=80000044 rd=0 val=00000000 mem=- csr=- trap=80000007:00000000 halt=0 mip=00000080
pc=80000044 inst=fc010113 next=80000048 rd=2 val=803fffb0 mem=- csr=- trap=- halt=0 mip=00000080
```

### 4.2 Exercise 3.5 & 3.10：效能計數器抑制（`mcountinhibit`）與 `WFI`
- **逐週期行為（`WFI`）**：執行到 `wfi` 時進入等待狀態，不再推進 `PC` 或累加 `minstret`；一旦 `mip & mie != 0`（即使 `mstatus.MIE == 0`）即於下一拍喚醒並 retire `wfi`（繼續執行後續開中斷指令）。
- **逐週期行為（`mcountinhibit`）**：計數器是否遞增取決於**該拍開始時**的 `mcountinhibit` 位元，因此凍結指令 `csrw mcountinhibit, INHIBIT_ALL` 本身仍會被計入該拍的 `mcycle` 與 `minstret`，下一拍才完全凍結。

**Retire log 節錄（`build/t3q1.log`，`wfi` 等待 1484 拍被喚醒後開 `mstatus.MIE` 觸發中斷）**：

```text
pc=800002d8 inst=00800613 next=800002dc rd=12 val=00000008 mem=- csr=- trap=- halt=0 mip=-
idle 1484
pc=800002dc inst=10500073 next=800002e0 rd=0 val=00000000 mem=- csr=- trap=- halt=0 mip=-
pc=800002e0 inst=30062073 next=800002e4 rd=0 val=00000000 mem=- csr=300:00001888 trap=- halt=0 mip=00000080
pc=800002e4 inst=00000000 next=80000044 rd=0 val=00000000 mem=- csr=- trap=80000007:00000000 halt=0 mip=00000080
```

## 5. 報告問題摘要（詳見 `notes/t3-q{1,2,3}.md`）

| 問題 | 預測 commit | 量測 commit |
|---|---|---|
| T3 Q1 | `f009929` | `aab7037` |
| T3 Q2 | `f009929` | `aab7037` |
| T3 Q3 | `f009929` | `aab7037` |

- **Q1（[t3-q1.md](t3-q1.md)）**：`t3q1` 實測 `cycles=140,634`、`instret=34,549`（`cycles - instret = 106,085`），checksum `4e53b8c6`、`6 of 8 ticks landed in the checksum`。6 次 checksum 中斷全數落在 `0x8000023c`（`divu`）且各已等 `idle 18`（前三次 `mtime == mtimecmp` 在 **`1554`, `3093`, `4632`**，第 4–6 次在 `6171, 7710, 9249`），精確加總 `102,000 + 108 + 2,949 + 1,020 + 8 = 106,085`。
- **Q2（[t3-q2.md](t3-q2.md)）**：`TICK_DIVISOR=28` 下，`irqtrap` 實測 `cycles=340,157`、`instret=255,200`（與考慮 prescaler phase 的預測 `340,155 / 255,203` 只差 2–3 cycles），`0 of 8 ticks landed in the checksum`；`perf` 所有輸出與 `TICK_DIVISOR=1` 完全不變（`17,028 / 12,846`）；`make cosim-programs TICK_DIVISOR=28` 全數 PASS。
- **Q3（[t3-q3.md](t3-q3.md)）**：自訂函式 `t3q3` 實測 `work=0868ea62`、`mcycle=322`、`minstret=50`、`event 1=272`、`event 2=9`、`events 3–8=0`（完全命中預測）。另實測將 `csrw mcountinhibit` 移到 `csrr mcycle` 之後：`mcycle=321`（−1）、`minstret=52`（+2），`321 - 52 = 269 ≠ 272`（events 1–8 不變），實證跨計數邊界會破壞分割式。
