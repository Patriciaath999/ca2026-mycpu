# CA2026 Lab 3 T1：單週期 RISC-V CPU（P76141542）

- Repository：<https://github.com/Patriciaath999/ca2026-mycpu>
- T1 程式碼：commit [`aae2429`](https://github.com/Patriciaath999/ca2026-mycpu/commit/aae2429)（在 `main`）
- 報告問題的預測與量測：分支 [`t1-q1-prediction`](https://github.com/Patriciaath999/ca2026-mycpu/tree/t1-q1-prediction) 的 `notes/t1-q{1,2,3}.md`
- 測試記錄來自 HEAD `6a694d6` 的乾淨 worktree（沒有未提交的修改）

[TOC]

## 1. 測試記錄

### `make test`

```
[info] Total number of tests run: 64
[info] Suites: completed 13, aborted 0
[info] Tests: succeeded 64, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
...
[info] Run completed in 11 minutes, 14 seconds.
[info] Total number of tests run: 60
[info] Suites: completed 14, aborted 0
[info] Tests: succeeded 60, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

第一段是共用模組（`common`）的 spec，第二段是 T1 的 14 個 suite（含 500 個隨機程式的 co-simulation）。

### `make test-riscv-tests`

```
[info] - should pass every rv32ui test of the bootcamp
[info]   + rv32ui: 40 of 40 passed
[info] Tests: succeeded 1, failed 0, canceled 0, ignored 0, pending 0
```

### `make test-riscv-tests MUTANT=sra`（必須失敗）

```
[info] - should pass every rv32ui test of the bootcamp (mutant sra: must fail) *** FAILED ***
[info]   + rv32ui: 37 of 40 passed
[info] Tests: succeeded 0, failed 1, canceled 0, ignored 0, pending 0
```

注入 `sra` mutant 後有 3 個 rv32ui 測試失敗，表示 riscv-tests 確實能抓到這個錯誤。

### `make test-programs`

```
PASS add (exit 0, 1 lines, cycles=570 instret=570)
PASS lw (exit 0, 1 lines, cycles=355 instret=355)
PASS beq (exit 0, 1 lines, cycles=211 instret=211)
PASS fibonacci (exit 0, 6 lines, cycles=2554443 instret=2554443)
PASS quicksort (exit 0, 2 lines, cycles=31237 instret=31237)
PASS sb (exit 0, 11 lines, cycles=22097 instret=22097)
PASS strings (exit 0, 9 lines, cycles=33624 instret=33624)
PASS muldiv (exit 0, 31 lines, cycles=578296 instret=578296)
PASS jit (exit 42, 1 lines, cycles=932 instret=932)
PASS qrcode (exit 0, 132 lines, cycles=5569372 instret=5569372)
PASS dhrystone (exit 0, 17 lines, cycles=276699 instret=276699)
PASS duremark (exit 0, 7 lines, cycles=1940413 instret=1940413)
PASS quiz-arith (exit 0, 7 lines, cycles=6125062 instret=6125062)
PASS quiz-sine (exit 0, 5 lines, cycles=6381202 instret=6381202)
PASS quiz-nn (exit 0, 7 lines, cycles=5467758 instret=5467758)
PASS quiz-enc (exit 0, 11 lines, cycles=5860487 instret=5860487)
check-model (expected): PASS (16 programs, T1, rv32i)
```

全部 16 個程式（12 個一般程式 + 4 個 `quiz-*` 組合語言作業）皆已通過，每個都是 `cycles = instret`（CPI = 1.000）；`make quiz` 在 T1 得分為 **100.0 / 100**（`build/rerun-quiz-20261223/1-single-cycle-quiz.log`）。

### `make check-rv32emu`

```
PASS add (exit 0, a0 0, 1 lines, cycles=570 instret=570)
...（12 個一般程式全部 PASS）
PASS quiz-arith (exit 0, a0 0, 7 lines, cycles=6125062 instret=6125062)
PASS quiz-sine (exit 0, a0 0, 5 lines, cycles=6381202 instret=6381202)
PASS quiz-nn (exit 0, a0 0, 7 lines, cycles=5467758 instret=5467758)
PASS quiz-enc (exit 0, a0 0, 11 lines, cycles=5860487 instret=5860487)
check-model (rv32emu): PASS (16 programs, T1, rv32i)
```

16 個程式與 `rv32emu` 輸出及回傳值 `a0` 完全一致。

### `make check-uart`

```
PASS uart (console on the UART): 62 bytes echoed in order, cycles=16734 instret=16734
PASS uart (console on PUTC): 62 bytes echoed in order, cycles=11791 instret=11791
check-model (uart): PASS
```

### `make cosim-programs`

```
PASS fibonacci: 2554443 records in 2554443 cycles (0 without a record) agree with the golden model, exit 0
PASS quicksort: 31237 records in 31237 cycles (0 without a record) agree with the golden model, exit 0
PASS sb: 22097 records in 22097 cycles (0 without a record) agree with the golden model, exit 0
PASS strings: 33624 records in 33624 cycles (0 without a record) agree with the golden model, exit 0
PASS jit: 932 records in 932 cycles (0 without a record) agree with the golden model, exit 42
PASS quiz-arith: 6125062 records in 6125062 cycles (0 without a record) agree with the golden model, exit 0
PASS quiz-sine: 6381202 records in 6381202 cycles (0 without a record) agree with the golden model, exit 0
PASS quiz-nn: 5467758 records in 5467758 cycles (0 without a record) agree with the golden model, exit 0
PASS quiz-enc: 5860487 records in 5860487 cycles (0 without a record) agree with the golden model, exit 0
```

## 2. 效能報告（`make bench` → `build/bench/t1.csv`）

| benchmark | cycles | instret | CPI | score | run_cycles |
|---|---|---|---|---|---|
| dhrystone | 244583 | 244582 | 1.000 | 1163 DMIPS/MHz×1000 | 276699 |
| duremark | 1909742 | 1909844 | 1.000 | 10472 DureMark/MHz×1000 | 1940413 |
| qrcode-table-L | 1071315 | 1071306 | 1.000 | – | 5569372 |
| qrcode-table-M | 1061134 | 1061125 | 1.000 | – | 5569372 |
| qrcode-table-Q | 1455952 | 1455943 | 1.000 | – | 5569372 |
| qrcode-table-H | 1881639 | 1881630 | 1.000 | – | 5569372 |
| qrcode-bitwise-L | 1136205 | 1136196 | 1.000 | – | 5951223 |
| qrcode-bitwise-M | 1170105 | 1170096 | 1.000 | – | 5951223 |
| qrcode-bitwise-Q | 1576484 | 1576475 | 1.000 | – | 5951223 |
| qrcode-bitwise-H | 1972512 | 1972503 | 1.000 | – | 5951223 |

原始 CSV：

```
task,variant,arch,benchmark,cycles,instret,cpi,score,score_unit,run_cycles,run_instret,run_cpi,exit
T1,single-cycle,rv32i,dhrystone,244583,244582,1.000,1163,DMIPS/MHz*1000,276699,276699,1.000,0
T1,single-cycle,rv32i,duremark,1909742,1909844,1.000,10472,DureMark/MHz*1000,1940413,1940413,1.000,0
T1,single-cycle,rv32i,qrcode-table-L,1071315,1071306,1.000,-,-,5569372,5569372,1.000,0
T1,single-cycle,rv32i,qrcode-table-M,1061134,1061125,1.000,-,-,5569372,5569372,1.000,0
T1,single-cycle,rv32i,qrcode-table-Q,1455952,1455943,1.000,-,-,5569372,5569372,1.000,0
T1,single-cycle,rv32i,qrcode-table-H,1881639,1881630,1.000,-,-,5569372,5569372,1.000,0
T1,single-cycle,rv32i,qrcode-bitwise-L,1136205,1136196,1.000,-,-,5951223,5951223,1.000,0
T1,single-cycle,rv32i,qrcode-bitwise-M,1170105,1170096,1.000,-,-,5951223,5951223,1.000,0
T1,single-cycle,rv32i,qrcode-bitwise-Q,1576484,1576475,1.000,-,-,5951223,5951223,1.000,0
T1,single-cycle,rv32i,qrcode-bitwise-H,1972512,1972503,1.000,-,-,5951223,5951223,1.000,0
```

整個程式（`run_*`）的 CPI 都是精確的 1.000。量測區間的 `cycles` 和 `instret` 之間的小差距（例如 dhrystone 差 1），
來自兩個計數器的讀取時間點不同，Q3 用 retire log 解釋了這一點。

## 3. Bootcamp 答案

`build/bootcamp.patch`（`make bootcamp-patch` 產生）附在本筆記的附件。

## 4. 練習逐週期解說（兩題代表）

### 4.1 Exercise 1.6：`MemoryAccess` 請求、等待與資料對齊
- **設計重點**：當指令為對齊的 load/store（`access = (load || store) && !misaligned`）時，`dmem.req.valid` 保持拉高直到收到 `dmem.resp.valid`；`done = !access || dmem.resp.valid`。若收到 `dmem.resp.bits.error`，回報 `fault` 交由 CPU 停機。
- **逐週期行為（以 UART FIFO 滿載時的 `sw` 為例）**：
  - **Cycle `t`**：`PC` 指向 `sw`，`MemoryAccess` 送出 `dmem.req.valid = 1`、`addr = 0x10000000`、`wstrb = 0xf`。UART TX FIFO 滿，回傳 `req.ready = 0`、`resp.valid = 0`，因此 `done = 0`，`CPU.completes = 0`，`PC` 凍結且不產生 retire record（retire log 記為 `idle`）。
  - **Cycle `t+k`**：UART 發送器取走一格使 FIFO 出現空位，當週期 `req.ready = 1`、`resp.valid = 1`，`done = 1`，`sw` 完成並 retire 一次，`PC` 於下個 clock edge 前進到 `pc + 4`。

### 4.2 Exercise 1.10：CPU Retire Record 與停機語意
- **設計重點**：只有在 `completes` 為真（非 stall 週期）時才拉高 `io.retire.valid`，使單筆指令不會在 stall 期間重複記數；若同時觸發 `halts`（例如不合法指令或 `BadAddress`），該指令仍會 retire 一次（`halt = haltCause`），但 `next_pc = pc`、`rd = 0`、`mem.valid = 0`，不改動任何架構狀態。
- **逐週期行為（以 Q2 `RAM_BYTES=1M` 的 `sw s1,20(sp)` 為例）**：
  - **Cycle 819**：`PC = 0x80000194` 存取 `0x803ffff4`，`DataBus` 即時回傳 `resp.valid = 1, error = 1` → `MemoryAccess.fault = 1` → `haltCause = 5 (BadAddress)`。當週期 `completes = 1` 輸出最後一筆 retire record（`halt=5, next=80000194, mem=-`），clock edge 時 `CPU.halted := true.B`。
  - **Cycle 820**：`halted == 1`，核心不再執行任何指令（retire log 顯示 `idle 1`），harness 讀取 `io.halted` 並以 `64 + 5 = 69` 結束模擬。

## 5. 找 Bug 說明（Exercise 1.3 與 1.7）

### 5.1 Exercise 1.3：`InstructionDecode.scala`（`jalr` 寫回來源錯誤）
- **症狀與發現方式**：執行 `RiscvTestsSpec`（`build/report-logs/11-bug13-riscv-tests.log`）時，`rv32ui-jalr` 在第 4 條指令（**cycle 5**，`pc = 0x80000010`，`jalr t0, 0(t1)`）失敗：
  - 核心寫入 `t0 <- 0x80000018`（跳轉目標位址），但參考模型預期 `t0 <- 0x80000014`（`pc + 4`），`rdValue` 訊號不符。
- **根因**：`InstructionDecode.scala` 第 99 行原本寫成：
  ```scala
  d.rd_source := Mux(d.load, RdSource.Load, Mux(d.jal, RdSource.Link, RdSource.Alu))
  ```
  漏了 `d.jalr`，使 `jalr` 選到 `RdSource.Alu`（計算出來的跳轉目標 `rs1 + imm`）而非 `RdSource.Link`（`pc + 4`）。
- **修正與理由**：改為 `Mux(d.jal || d.jalr, RdSource.Link, RdSource.Alu)`。依 RV32I 規格，`jal` 與 `jalr` 皆須將 `pc + 4` 寫入 `rd`。修正後 40/40 `rv32ui` 全部通過。

### 5.2 Exercise 1.7：`DataBus.scala`（匯流排未轉傳裝置的 `resp.valid`）
- **症狀與發現方式**：在 `DataBus.scala` 第 46 行，當位址命中裝置區域時原本寫成：
  ```scala
  io.core.resp.valid := io.core.req.valid
  ```
  執行會產生 backpressure 的測試（如 `T1UartSpec`／`T1CpuSpec` 測試 FIFO 滿載時的 held store，或 Q1 第 9 節不讀 `STATUS` 直接寫 `TXDATA`）時，在 FIFO 已滿的寫入週期，UART 的 `resp.valid` 為 `0`，但 `DataBus` 卻強行回傳 `io.core.resp.valid = 1`，導致核心誤判 `sw` 已完成而跳過等待、直接丟失字元。
- **修正與理由**：改為 `io.core.resp.valid := Mux1H(select, io.devices.map(_.resp.valid))`，讓核心真正看到被選中裝置的回應訊號，才能在裝置未完成時保持 stall 並確保不掉字。

## 6. 報告問題

指定參數（`make my-params`）：Q1 `UART_DIVIDER = 15`，Q2 `RAM_BYTES = 1048576`，Q3 `LOOPS = 1600, 400`。
每個預測都在量測之前提交並推送；harness 的執行戳記（`pred=T1.Q<m>@<commit>`）記錄了是哪個預測。

| 問題 | 預測 commit | 量測 commit |
|---|---|---|
| Q1，D = 15 | `8d5fa2a` | `c984e18` |
| Q1，D = 1 | `9f88ab3` | `434dd38` |
| Q1，不讀 STATUS | `7ce3afe` | `38aae7a` |
| Q2 | `0ea1904` | `ceb509b`、`4d3e329` |
| Q3 | `62c3491` | `6a694d6` |

### Q1. UART 當 console

**預測方法**：反組譯兩個 build 的 `platform_putchar`，並寫一個 RV32I 指令集模擬器（CPI = 1）
加上 UART 的逐週期模型（TX `Queue(8)` + bootcamp `UartTx(D)`，每個位元組 10D+1 週期）。
用 SimCtrl 版校正，算出 33624 週期、232 bytes，和 README 的數字相同。

**指令**

```
make verilator UART_DIVIDER=15
make -C ../software strings CONSOLE_UART=1 BUILD=../build/uart
make sim UART_DIVIDER=15 ELF=../build/uart/sw/mycpu/rv32i/strings.elf SIM_ARGS=+retire-log=q1-d15.log
```

| | D = 15 預測 | D = 15 量測 | D = 1 預測 | D = 1 量測 | SimCtrl 版 |
|---|---|---|---|---|---|
| `cycles` | 54461 | **54461** | 36408 | **36408** | 33624 |
| `instret` | 54461 | **54461** | 36408 | **36408** | 33624 |
| 讀 `STATUS` | 2811 | **2811** | 232 | **232** | – |
| 其中 `tx_ready = 0` | 2579 | **2579** | 0 | **0** | – |

**核心有沒有等 UART？** 有等，但 `cycles` 仍然等於 `instret`。`uart_putc` 先輪詢 `STATUS.tx_ready`，
等到 FIFO 有空位才寫 `TXDATA`，所以寫入永遠不會被 hold，核心從不 stall。
等待的形式是 `beqz` 迴圈多繞幾圈：D = 15 時繞了 2579 圈，每圈 7 條指令，共 18053 個週期。

**多出來的指令從哪來**：相對 SimCtrl 版多了 20837 條。
其中 232 × 12 = 2784 條是 `uart_putc` 的固定開銷（每個字元 16 條，SimCtrl 版是 4 條），
另外 18053 條是輪詢。UART 每 151 週期送一個位元組，但 `printf` 是一陣一陣地吐字元，
所以第一行 banner（27 個字元，超過 FIFO 8 格加發送器 1 格）還沒印完，FIFO 就滿了。

**第二個 divider（D = 1）**：只用 D = 15 的量測來預測。54461 − 2579 × 7 = 36408 是完全不用等時的數字。
D = 15 的 log 裡，兩次寫 `TXDATA` 最少隔 20 個週期，而 D = 1 時一個位元組 12 個週期就送完，
所以 FIFO 永遠不會滿。

**不讀 `STATUS` 就寫 `TXDATA` 的程式**：`instret` 是 33624，和 D 無關。
FIFO 滿時，UART 不回應寫入（D12），核心停在那條 `sw` 上不 retire，所以 `cycles` 不再等於 `instret`。
把 SimCtrl 版的 `platform_putchar` 改成直接寫 `TXDATA`，在 D = 15 上實測：
`cycles = 54369`、`instret = 33624`，retire log 的 `idle` 加起來 20745 個週期，232 個字元全部印出，都和模型一致。
它能不能印出每個字元，取決於 1.6（等到 `resp.valid` 才完成）、1.7（把 UART 的 `ready` / `resp` 送回核心）、
1.1（PC 只在 commit 時前進）和 1.10（只有完成的指令才產生記錄）。

*(此行為亦直接印證第 5.2 節 Exercise 1.7 的修正。)*

### Q2. 較小的 RAM

**預測**：`link.ld` 的 `LENGTH = 4M` 是寫死的，所以 `__stack_top` 永遠是 0x80400000，在 1 MiB RAM 外面。
第一次碰到堆疊的是 `main` 的 prologue，所以會 fault。

```
make verilator RAM_BYTES=1048576
make sim RAM_BYTES=1048576 ELF=../build/sw/mycpu/rv32i/quicksort.elf SIM_ARGS=+retire-log=q2.log
```

exit code **69**，最後一行：

```
sim: halted: cause=5 (bad-address) pc=0x80000194 cycles=820 instret=819
```

retire log 的最後幾行：

```
pc=8000000c inst=ff810113 ... rd=2 val=80400000    # crt0: la sp, __stack_top
pc=80000190 inst=fe010113 ... rd=2 val=803fffe0    # main: addi sp,sp,-32
pc=80000194 inst=00912a23 next=80000194 rd=0 val=00000000 mem=- csr=- trap=- halt=5 mip=-
idle 1
end cycles=820 instret=819 halt=5
```

| | 預測 | 量測 |
|---|---|---|
| 結果、原因 | fault，bad-address（5）| fault，bad-address（5）|
| 最後一筆記錄 | 0x80000194 `sw s1,20(sp)` | 0x80000194 `sw s1,20(sp)` |
| 位址 | 0x803FFFF4 | 0x803FFFF4 |
| exit code | 69 | 69 |
| `instret` | 819 | 819 |
| `cycles` | 819 | **820** |

**路徑**：0x803FFFF4 不在 RAM、UART、SimCtrl 任何一個區域，`DataBus`（1.7）當場回應 `error`；
`MemoryAccess`（1.6）回報 `fault`；`CPU`（1.9）以 `BadAddress` = 5 停機。
停機的指令也會 retire（1.10），但不改任何狀態（`next = pc`、`mem = -`）；harness 回傳 64 + 5 = 69。

**`cycles` 差 1 的原因**：`CPU.halted` 是暫存器，在停機那個週期結束時才變成 1，
harness 在下一個週期才看到它，而那個週期沒有 retire（`idle 1`），所以停機時一定是 `cycles = instret + 1`。

**最小修正**（不改 RTL）：`link.ld` 的 `LENGTH = 4M` 改成 `LENGTH = 1M`，讓堆疊頂端變成 0x80100000。
我沒有改倉庫裡的 `link.ld`（其他程式和 task 都在用），而是複製一份改好的，只在這次 build 使用：

```
sed "s/LENGTH = 4M/LENGTH = 1M/" software/runtime/link.ld > build/q2/link-1m.ld
make -C ../software quicksort BUILD=../build/q2ram \
  LDFLAGS="-march=rv32i -mabi=ilp32 -nostdlib -static -T ../build/q2/link-1m.ld -Wl,--no-warn-rwx-segments"
make sim RAM_BYTES=1048576 ELF=../build/q2ram/sw/mycpu/rv32i/quicksort.elf
```

```
n=200 min=-8376441 max=8366059
sorted=1 checksum=0xbbb77bac
cycles=31237 instret=31237
```

exit 0，輸出和 `expected.txt` 相同。整個程式只有兩條指令不同：`_start` 的 `auipc sp` 和 `malloc` 裡的 heap 上限。

### Q3. 計算迴圈

```
make -C ../software dhrystone LOOPS=1600 BUILD=../build/loops1600
make -C ../software dhrystone LOOPS=400  BUILD=../build/loops400
make sim ELF=../build/loops1600/sw/mycpu/rv32i/dhrystone.elf SIM_ARGS=+retire-log=q3-1600.log
make sim ELF=../build/loops400/sw/mycpu/rv32i/dhrystone.elf  SIM_ARGS=+retire-log=q3-400.log
```

| | LOOPS = 1600 | LOOPS = 400 |
|---|---|---|
| `perf: cycles` | 782483 | 195683 |
| `perf: instret` | 782482 | 195682 |
| `perf: cycles/loop` | 489 | 489 |

（預測與量測完全相同。）

**只用兩次量測算出**：

```
每圈週期數    = (782483 − 195683) / (1600 − 400) = 586800 / 1200 = 489
迴圈外的週期數 = 782483 − 1600 × 489 = 83   （400：195683 − 400 × 489 = 83）
```

程式印出的 `perf: cycles/loop` 是 `cycles / LOOPS` 的整數除法（489.05、489.21），
把迴圈外的 83 週期也平均進去了，只是剛好都截成 489。LOOPS ≤ 83 時它就會偏大 1 以上。

**為什麼 `perf: cycles` 和 `perf: instret` 差一個常數**：

| | 讀 CYCLE_LO（0x10001008）| 讀 INSTRET_LO（0x10001010）| 相距 |
|---|---|---|---|
| 開始 | 第 11053 筆，值 11051 | 第 11093 筆，值 11091 | 40 筆 |
| 結束（1600）| 第 793536 筆，值 793534 | 第 793575 筆，值 793573 | 39 筆 |
| 結束（400）| 第 206736 筆 | 第 206775 筆 | 39 筆 |

```
perf: cycles  = 793534 − 11051 = 782483
perf: instret = 793573 − 11091 = 782482
```

每個週期都 retire 一條指令，但兩個計數器的讀取時間點不同。開始時多出來的那一筆是
`pc=80000888 lui s5,0x80003`：編譯器把它排在 `read_cycle` 和 `read_instret` 之間，結束時則沒有對應的指令。
這段程式碼和 LOOPS 無關，所以差值永遠是 1。
