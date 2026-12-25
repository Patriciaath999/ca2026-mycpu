# CA2026 Lab 3 T2：RV32IM 乘除法與迭代除法器（P76141542）

- Repository：<https://github.com/Patriciaath999/ca2026-mycpu>
- 預測與量測筆記：[notes/t2-q1.md](t2-q1.md)、[notes/t2-q2.md](t2-q2.md)、[notes/t2-q3.md](t2-q3.md)
- 測試紀錄來源：`build/rerun-all-20261221-0430/`、`build/rerun-quiz-20261223/`、`build/bench/t2.csv`

[TOC]

## 1. 測試紀錄

### `make test` 與 `make test-riscv-tests`

```text
[info] + rv32ui: 40 of 40 passed
[info] + rv32um: 8 of 8 passed
[info] Total number of tests run: 70
[info] Suites: completed 14, aborted 0
[info] Tests: succeeded 70, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

- Mutant 驗證全部抓出預期失敗：`sra` 失敗 `rv32ui-lui, sra, srai`；`no-sign-fix` 失敗 `rv32um-div, rem`；`mulh` mutant 失敗 `rv32um-mulh`；`no-div-stall` 失敗 `rv32um-div, divu, rem, remu`。

### `make test-riscv-tests`

```text
[info] RiscvTestsSpec:
[info] The T2 core
[info] - should pass every rv32ui test of the bootcamp and every rv32um test
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info] Total number of tests run: 1
[info] Suites: completed 1, aborted 0
[info] Tests: succeeded 1, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

### `make test-programs`

```text
PASS add (exit 0, 1 lines, cycles=570 instret=570)
PASS lw (exit 0, 1 lines, cycles=355 instret=355)
PASS beq (exit 0, 1 lines, cycles=211 instret=211)
PASS fibonacci (exit 0, 6 lines, cycles=2552640 instret=2552640)
PASS quicksort (exit 0, 2 lines, cycles=26150 instret=25606)
PASS sb (exit 0, 11 lines, cycles=14661 instret=10037)
PASS strings (exit 0, 9 lines, cycles=13602 instret=8570)
PASS muldiv (exit 0, 31 lines, cycles=176920 instret=92354)
PASS jit (exit 42, 1 lines, cycles=792 instret=792)
PASS qrcode (exit 0, 132 lines, cycles=3704176 instret=3205294)
PASS dhrystone (exit 0, 17 lines, cycles=272217 instret=270653)
PASS duremark (exit 0, 7 lines, cycles=941560 instret=938432)
PASS quiz-arith (exit 0, 7 lines, cycles=3629906 instret=3349746)
PASS quiz-sine (exit 0, 5 lines, cycles=4619849 instret=4616721)
PASS quiz-nn (exit 0, 7 lines, cycles=3630726 instret=3622702)
PASS quiz-enc (exit 0, 11 lines, cycles=4418996 instret=4415256)
check-model (expected): PASS (16 programs, T2, rv32im)
```

### `make check-rv32emu`

```text
PASS add (exit 0, a0 0, 1 lines, cycles=570 instret=570)
PASS lw (exit 0, a0 0, 1 lines, cycles=355 instret=355)
PASS beq (exit 0, a0 0, 1 lines, cycles=211 instret=211)
PASS fibonacci (exit 0, a0 0, 6 lines, cycles=2552640 instret=2552640)
PASS quicksort (exit 0, a0 0, 2 lines, cycles=26150 instret=25606)
PASS sb (exit 0, a0 0, 11 lines, cycles=14661 instret=10037)
PASS strings (exit 0, a0 0, 9 lines, cycles=13602 instret=8570)
PASS muldiv (exit 0, a0 0, 31 lines, cycles=176920 instret=92354)
PASS jit (exit 42, a0 42, 1 lines, cycles=792 instret=792)
PASS qrcode (exit 0, a0 0, 132 lines, cycles=3704176 instret=3205294)
PASS dhrystone (exit 0, a0 0, 17 lines, cycles=272217 instret=270653)
PASS duremark (exit 0, a0 0, 7 lines, cycles=941560 instret=938432)
PASS quiz-arith (exit 0, a0 0, 7 lines, cycles=3629906 instret=3349746)
PASS quiz-sine (exit 0, a0 0, 5 lines, cycles=4619849 instret=4616721)
PASS quiz-nn (exit 0, a0 0, 7 lines, cycles=3630726 instret=3622702)
PASS quiz-enc (exit 0, a0 0, 11 lines, cycles=4418996 instret=4415256)
check-model (rv32emu): PASS (16 programs, T2, rv32im)
```

### `make check-uart`

```text
PASS uart (console on the UART): 62 bytes echoed in order, cycles=16731 instret=16595
PASS uart (console on PUTC): 62 bytes echoed in order, cycles=11768 instret=11632
check-model (uart): PASS
```

### `make cosim-programs`

```text
[info] PASS quicksort: 25606 records in 26150 cycles (544 without a record) agree with the golden model, exit 0
[info] PASS sb: 10037 records in 14661 cycles (4624 without a record) agree with the golden model, exit 0
[info] PASS strings: 8570 records in 13602 cycles (5032 without a record) agree with the golden model, exit 0
[info] PASS muldiv: 92354 records in 176920 cycles (84566 without a record) agree with the golden model, exit 0
[info] PASS qrcode: 3205294 records in 3704176 cycles (498882 without a record) agree with the golden model, exit 0
[info] PASS dhrystone: 270653 records in 272217 cycles (1564 without a record) agree with the golden model, exit 0
[info] PASS duremark: 938432 records in 941560 cycles (3128 without a record) agree with the golden model, exit 0
[info] PASS quiz-arith: 3349746 records in 3629906 cycles (280160 without a record) agree with the golden model, exit 0
[info] PASS quiz-sine: 4616721 records in 4619849 cycles (3128 without a record) agree with the golden model, exit 0
[info] PASS quiz-nn: 3622702 records in 3630726 cycles (8024 without a record) agree with the golden model, exit 0
[info] PASS quiz-enc: 4415256 records in 4418996 cycles (3740 without a record) agree with the golden model, exit 0
[info] PASS fibonacci: 2552640 records in 2552640 cycles (0 without a record) agree with the golden model, exit 0
[info] PASS jit: 792 records in 792 cycles (0 without a record) agree with the golden model, exit 42
```

### `make quiz`

```text
quiz on task 2 (model t2)
quiz score on task 2: 100.0 / 100
```

## 2. 效能報告（`make bench` → `build/bench/t2.csv`）

| variant | arch | benchmark | cycles | instret | CPI | score |
|---|---|---|---:|---:|---:|---:|
| div34 | rv32i | dhrystone | 244,583 | 244,582 | 1.000 | 1163 DMIPS/MHz×1000 |
| div34 | rv32i | duremark | 1,909,742 | 1,909,844 | 1.000 | 10472 DureMark/MHz×1000 |
| div34 | rv32im | dhrystone | 243,083 | 243,082 | 1.000 | 1170 DMIPS/MHz×1000 |
| div34 | rv32im | duremark | 921,043 | 921,145 | 1.000 | 21714 DureMark/MHz×1000 |
| div34 | rv32im | qrcode-table-L | 722,306 | 630,123 | 1.146 | – |
| div34 | rv32im | qrcode-table-M | 730,274 | 637,717 | 1.145 | – |
| div34 | rv32im | qrcode-table-Q | 959,320 | 825,487 | 1.162 | – |
| div34 | rv32im | qrcode-table-H | 1,200,144 | 1,023,199 | 1.173 | – |
| div66 | rv32im | dhrystone | 243,083 | 243,082 | 1.000 | 1170 DMIPS/MHz×1000 |
| div66 | rv32im | duremark | 921,043 | 921,145 | 1.000 | 21714 DureMark/MHz×1000 |
| div66 | rv32im | qrcode-table-L | 809,058 | 630,123 | 1.284 | – |
| div66 | rv32im | qrcode-table-M | 817,378 | 637,717 | 1.282 | – |
| div66 | rv32im | qrcode-table-Q | 1,085,272 | 825,487 | 1.315 | – |
| div66 | rv32im | qrcode-table-H | 1,366,672 | 1,023,199 | 1.336 | – |

`rv32im` 讓 DureMark 分數從 `10,472` 翻倍到 `21,714`（乘法單週期完成且省去大量軟體乘法迴圈）；QR 編碼器因含大量 `div`/`rem`，在 `div34` 上 CPI 為 `1.145–1.173`，在 `div66` 上升至 `1.282–1.336`。

## 3. Bootcamp 答案

沿用 `build/bootcamp.patch`（`Alu`, `BranchUnit`, `DecodeRows`, `Forward`, `LoadExtend`, `PipelineFlush`, `UartTx` 全部通過 `make check-bootcamp`）。

## 4. 練習逐週期解說（兩題代表）

### 4.1 Exercise 2.2：`Multiplier`（單一 33×33 有號乘法器）
- **設計重點**：將 `a`、`b` 各自擴展成 33-bit 有號數（有號操作做 sign-extend，無號操作最高位補 `0`），一次算出 66-bit 乘積；`mul` 取低 32 位，`mulh`/`mulhsu`/`mulhu` 取 `[63:32]`。
- **逐週期行為**：純組合邏輯，在同一週期內完成乘積計算並透過 `Execute.io.result` 寫回暫存器檔，不造成任何 stall（CPI = 1）。

**Retire log 節錄（`build/t2-muldiv.log`，`mul a3, a1, a2` 與 `mulh a4, a1, a2` 前後皆無 `idle`，單拍完成）**：

```text
pc=800000d4 inst=05f12423 next=800000d8 rd=0 val=00000000 mem=w:803fffb8:4:00000000 csr=- trap=- halt=0 mip=-
pc=800000d8 inst=02c586b3 next=800000dc rd=13 val=00000001 mem=- csr=- trap=- halt=0 mip=-
pc=800000dc inst=04512623 next=800000e0 rd=0 val=00000000 mem=w:803fffbc:4:00000000 csr=- trap=- halt=0 mip=-
pc=800000e0 inst=02c59733 next=800000e4 rd=14 val=00000000 mem=- csr=- trap=- halt=0 mip=-
```

### 4.2 Exercise 2.3 & 2.5：`Divider`（Restoring 迭代除法器與狀態機）
- **逐週期行為（`DIV_LATENCY = 34`，以 Q3 的 `34 / 1 = 34` 為例）**：
  - **Cycle `C`（Idle）**：`req.valid && req.ready` 握手，鎖存運算元；若為特殊除法（`b == 0` 或 `INT_MIN / -1`）直接進入 Done（下一週期輸出，共 `idle 1` + 1 retire = 2 cycles）；一般除法進入 Setup。
  - **Cycle `C+1`（Setup）**：取絕對值並記錄結果正負號，`remainder := 0`、`quotient := |a|`、`divisor := |b|`、`count := 0`。
  - **Cycle `C+2`～`C+33`（Run，32 拍）**：每拍做 `shifted = (remainder << 1) | quotient[31]`，若 `shifted >= divisor` 則減去並將商最低位設 `1`，否則還原並補 `0`。期間 `busy = 1`、`resp.valid = 0`，核心凍結 `PC` 且 `wen = 0`。
  - **Cycle `C+34`（Done）**：套用結果正負號並拉高 `resp.valid = 1`，指令 retire 寫回 `rd`；若途中收到 `kill`，立即取消並回到 Idle、抑制 `resp.valid`。

**Retire log 節錄（`build/t2-q3-window.log`，`div s11, s11, a7` 停頓 34 拍後寫回 `0x22`）**：

```text
pc=80000da0 inst=40688333 next=80000da4 rd=6 val=00000001 mem=- csr=- trap=- halt=0 mip=-
idle 34
pc=80000da4 inst=031dcdb3 next=80000da8 rd=27 val=00000022 mem=- csr=- trap=- halt=0 mip=-
```

**VCD 波形節錄（`build/t2-q3.vcd`，`python3 build/t2-q3-samples.py`）**：

```text
cycle 8615 (C   ): pc=80000da4 state=00 reqV=1 reqR=1 busy=0 resp=0 wen=0 count=0  q=00000022 d=00000001 r=00000000
cycle 8616 (C+1 ): pc=80000da4 state=01 reqV=1 reqR=0 busy=1 resp=0 wen=0 count=0  q=00000022 d=00000001 r=00000000
cycle 8618 (C+3 ): pc=80000da4 state=10 reqV=1 reqR=0 busy=1 resp=0 wen=0 count=1  q=00000044 d=00000001 r=00000000
cycle 8619 (C+4 ): pc=80000da4 state=10 reqV=1 reqR=0 busy=1 resp=0 wen=0 count=2  q=00000088 d=00000001 r=00000000
cycle 8649 (C+34): pc=80000da4 state=11 reqV=1 reqR=0 busy=1 resp=1 wen=1 count=0  q=00000022 d=00000001 r=00000000
cycle 8650 (C+35): pc=80000da8 state=00 reqV=0 reqR=1 busy=0 resp=0 wen=0 count=0  q=00000022 d=00000001 r=00000000
```

## 5. 找 Bug 說明（Exercise 2.6：`2-rv32im/.../Execute.scala`）

- **症狀與發現方式**：在 `Execute.scala` 第 102 行，原本寫成：
  ```scala
  io.done := !io.m.div || divider.io.req.ready
  ```
  執行 `RiscvTestsSpec`（`rv32um-div/divu/rem/remu`）與 `T2CpuSpec` 時，在發出除法的第一個週期（除法器尚在 Idle，`req.ready = 1`），`io.done` 就立刻為 `1`，導致核心不等 34 週期就直接把無效的 `resp.bits` 寫回 `rd` 並推進 `PC`。
- **修正與理由**：改為 `io.done := !io.m.div || divider.io.resp.valid`。只有當除法器完成運算並拉高 `resp.valid` 時，`Execute` 才允許完成與提交。

## 6. 報告問題摘要（詳見 `notes/t2-q{1,2,3}.md`）

| 問題 | 預測 commit | 量測 commit |
|---|---|---|
| T2 Q1 | `f009929` | `aab7037` |
| T2 Q2 | `f009929` | `aab7037` |
| T2 Q3 | `f009929` | `aab7037` |

- **Q1（[t2-q1.md](t2-q1.md)）**：QR 文字 `MYCPU P76141542 471` 在 `div34`／`div66` 兩組 `instret` 完全相同（`2,061,435`），總週期分別為 **`2,336,223`** 與 **`2,594,847`**；實測共 **8,082** 次普通除法（`0` 次特殊除法），差值 `258,624 = 8082 × 32` 完全吻合（靜態預測少算了 `apply_mask` 迴圈）。另於 `muldiv.elf` 實測 42 筆特殊除法，在 `div34` 與 `div66` 皆為 **`idle 1` + 1 retire = 2 cycles**。
- **Q2（[t2-q2.md](t2-q2.md)）**：Dhrystone `LOOPS=200` 區間實測 `rv32i` **`97,883 / 97,882`**、`rv32im` **`97,283 / 97,282`**（與預測逐週期吻合，省 600 cycles）；並從 retire log 證實 **`1 / 10`** 在 `rv32i` libgcc `__udivsi3` 僅花 **12** 條指令，比硬體 `divu` 的 **35** cycles（34 stall + 1 retire）快近 3 倍。
- **Q3（[t2-q3.md](t2-q3.md)）**：從 `build/t2-q3.vcd` 擷取第二筆普通除法（`pc=0x80000da4`, `div s11, s11, a7`, `34 / 1 = 34`）逐週期波形：`C=8615` 握手、`8615..8648` 連續 34 拍 `pc` 凍結且 `wen=0`、`C+34=8649` 回覆並寫回 `0x22`，前兩次迭代的 `q / r / d` 狀態與預測公式完全一致。
