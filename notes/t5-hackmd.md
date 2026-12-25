# CA2026 Lab 3 T5：AXI4-Lite SoC、Crossbar、VGA 與 UART Shell（P76141542）

- Repository：<https://github.com/Patriciaath999/ca2026-mycpu>
- 預測與量測筆記：[notes/t5-q1.md](t5-q1.md)、[notes/t5-q2.md](t5-q2.md)、[notes/t5-q3.md](t5-q3.md)
- 測試紀錄來源：`build/rerun-all-20261221-0430/`、`build/rerun-quiz-20261223/`、`build/act4/run/mycpu-t5-*/summary.log`、`build/bench/t5.csv`

[TOC]

## 1. 測試紀錄

### `make test` 與 `make test-riscv-tests`

```text
[info] + rv32ui: 40 of 40 passed (Stall / Forward / EarlyBranch)
[info] + rv32um: 8 of 8 passed (Stall / Forward / EarlyBranch)
[info] Total number of tests run: 116
[info] Suites: completed 14, aborted 0
[info] Tests: succeeded 116, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

- 含 `t3mi`、`t5bus`、AXI4-Lite 協定檢查器、Crossbar、RAM、Boot ROM、VGA 黃金畫面與 UART shell 測試全部通過。

### `make act4`（SoC＋Mutant 驗證）

| Target | ACT4 結果 | 備註 |
|---|---:|---|
| `mycpu-t5-forward` | **101 / 101 passed** | 0 failed |
| `mycpu-t5-forward-no-decerr` (mutant) | **99 / 101 passed** | 必須失敗（2 failed） |
| `mycpu-t5-forward-sra` (mutant) | **99 / 101 passed** | 必須失敗（2 failed） |

### `make test-riscv-tests`

```text
[info] RiscvTestsSpec:
[info] The SoC with the Stall pipeline
[info] - should pass every rv32ui, rv32um, t3mi and t5bus test
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info]   + t3mi: 9 of 9 passed
[info]   + t5bus: 4 of 4 passed
[info] The SoC with the Forward pipeline
[info] - should pass every rv32ui, rv32um, t3mi and t5bus test
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info]   + t3mi: 9 of 9 passed
[info]   + t5bus: 4 of 4 passed
[info] The SoC with the EarlyBranch pipeline
[info] - should pass every rv32ui, rv32um, t3mi and t5bus test
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info]   + t3mi: 9 of 9 passed
[info]   + t5bus: 4 of 4 passed
[info] Total number of tests run: 3
[info] Suites: completed 1, aborted 0
[info] Tests: succeeded 3, failed 0, canceled 0, ignored 0, pending 0
[info] All tests passed.
```

### `make test-programs`（Forward）

```text
PASS add (exit 0, 1 lines, cycles=1466 instret=580)
PASS lw (exit 0, 1 lines, cycles=904 instret=365)
PASS beq (exit 0, 1 lines, cycles=527 instret=221)
PASS fibonacci (exit 0, 6 lines, cycles=3987500 instret=2552650)
PASS quicksort (exit 0, 2 lines, cycles=42871 instret=25616)
PASS sb (exit 0, 11 lines, cycles=23681 instret=10047)
PASS strings (exit 0, 9 lines, cycles=21200 instret=8580)
PASS muldiv (exit 0, 31 lines, cycles=252247 instret=92364)
PASS jit (exit 42, 1 lines, cycles=1728 instret=802)
PASS qrcode (exit 0, 132 lines, cycles=5920339 instret=3217141)
PASS dhrystone (exit 0, 17 lines, cycles=546127 instret=273310)
PASS duremark (exit 0, 7 lines, cycles=1781611 instret=941354)
PASS ecall (exit 0, 8 lines, cycles=9498 instret=4752)
PASS irqtrap (exit 0, 4 lines, cycles=49478 instret=31557)
PASS hazards (exit 0, 1 lines, cycles=908 instret=511)
PASS perf (exit 0, 4 lines, cycles=30577 instret=13007)
PASS quiz-arith (exit 0, 7 lines, cycles=6340217 instret=3349704)
PASS quiz-sine (exit 0, 5 lines, cycles=8618849 instret=4616727)
PASS quiz-nn (exit 0, 7 lines, cycles=6570543 instret=3622692)
PASS quiz-enc (exit 0, 11 lines, cycles=7578385 instret=4415230)
PASS t3q1 (exit 0, 4 lines, cycles=154597 instret=34556)
PASS t3q3 (exit 0, 4 lines, cycles=24903 instret=11120)
PASS t4q2 (exit 0, 0 lines, cycles=903 instret=451)
PASS t4q3 (exit 0, 0 lines, cycles=207 instret=78)
PASS t4q3-loop (exit 0, 0 lines, cycles=367 instret=143)
check-model (expected): PASS (25 programs, T5, rv32im_zicsr)
```

### `make check-rv32emu`（Forward）

```text
PASS add (exit 0, a0 0, 1 lines, cycles=1466 instret=580)
PASS lw (exit 0, a0 0, 1 lines, cycles=904 instret=365)
PASS beq (exit 0, a0 0, 1 lines, cycles=527 instret=221)
PASS fibonacci (exit 0, a0 0, 6 lines, cycles=3987500 instret=2552650)
PASS quicksort (exit 0, a0 0, 2 lines, cycles=42871 instret=25616)
PASS sb (exit 0, a0 0, 11 lines, cycles=23681 instret=10047)
PASS strings (exit 0, a0 0, 9 lines, cycles=21200 instret=8580)
PASS muldiv (exit 0, a0 0, 31 lines, cycles=252247 instret=92364)
PASS jit (exit 42, a0 42, 1 lines, cycles=1728 instret=802)
PASS qrcode (exit 0, a0 0, 132 lines, cycles=5920339 instret=3217141)
PASS dhrystone (exit 0, a0 0, 17 lines, cycles=546127 instret=273310)
PASS duremark (exit 0, a0 0, 7 lines, cycles=1781611 instret=941354)
PASS hazards (exit 0, a0 0, 1 lines, cycles=908 instret=511)
PASS quiz-arith (exit 0, a0 0, 7 lines, cycles=6340217 instret=3349704)
PASS quiz-sine (exit 0, a0 0, 5 lines, cycles=8618849 instret=4616727)
PASS quiz-nn (exit 0, a0 0, 7 lines, cycles=6570543 instret=3622692)
PASS quiz-enc (exit 0, a0 0, 11 lines, cycles=7578385 instret=4415230)
check-model (rv32emu): PASS (17 programs, T5, rv32im_zicsr)
```

### `make cosim-programs`（Forward）

```text
[info] PASS fibonacci: 2552650 records in 3987500 cycles (1434850 without a record) agree with the golden model, exit 0
[info] PASS quicksort: 25616 records in 42871 cycles (17255 without a record) agree with the golden model, exit 0
[info] PASS sb: 10047 records in 23681 cycles (13634 without a record) agree with the golden model, exit 0
[info] PASS strings: 8580 records in 21200 cycles (12620 without a record) agree with the golden model, exit 0
[info] PASS muldiv: 92364 records in 252247 cycles (159883 without a record) agree with the golden model, exit 0
[info] PASS jit: 802 records in 1728 cycles (926 without a record) agree with the golden model, exit 42
[info] PASS qrcode: 3217141 records in 5920339 cycles (2703198 without a record) agree with the golden model, exit 0
[info] PASS dhrystone: 273310 records in 546127 cycles (272817 without a record) agree with the golden model, exit 0
[info] PASS duremark: 941354 records in 1781611 cycles (840257 without a record) agree with the golden model, exit 0
[info] PASS ecall: 4760 records in 9498 cycles (4738 without a record) agree with the golden model, exit 0
[info] PASS perf: 13007 records in 30577 cycles (17570 without a record) agree with the golden model, exit 0
[info] PASS irqtrap: 31565 records in 49478 cycles (17913 without a record) agree with the golden model, exit 0
[info] PASS vgatest: 679701 records in 1609895 cycles (930194 without a record) agree with the golden model, exit 0
[info] PASS quiz-arith: 3349704 records in 6340217 cycles (2990513 without a record) agree with the golden model, exit 0
[info] PASS quiz-sine: 4616727 records in 8618849 cycles (4002122 without a record) agree with the golden model, exit 0
[info] PASS quiz-nn: 3622692 records in 6570543 cycles (2947851 without a record) agree with the golden model, exit 0
[info] PASS quiz-enc: 4415230 records in 7578385 cycles (3163155 without a record) agree with the golden model, exit 0
```

### `make test-riscv-tests MUTANT=no-decerr`（必須失敗）

```text
[info] RiscvTestsSpec:
[info] The SoC with the Forward pipeline
[info] - should pass every rv32ui, rv32um, t3mi and t5bus test (mutant no-decerr: must fail) *** FAILED ***
[info]   + rv32ui: 40 of 40 passed
[info]   + rv32um: 8 of 8 passed
[info]   + t3mi: 8 of 9 passed
[info]   + t5bus: 3 of 4 passed
[info] Tests: succeeded 0, failed 1, canceled 0, ignored 0, pending 0
```

注入 `no-decerr` mutant 後，`t3mi-misaligned`（存取未對映位址 `0x30000004`）與 `t5bus-decerr`（存取 `0x30000000`）皆因未產生 load access fault（`mcause = 5`）而被抓出。

### `make check-vga`

```text
  RUN     vgatest.elf: 1 frame(s), cycles=1609895 instret=679701
  RUN     nyancat.elf: 1 frame(s), cycles=1609362 instret=513512
  PASS    vgatest-1: equals the golden frame
  PASS    nyancat-1: equals the golden frame
  MUTANT  VGA_SHIFT=1: the picture one pixel late
  RUN     vgatest.elf: 1 frame(s), cycles=1609895 instret=679701
  RUN     nyancat.elf: 1 frame(s), cycles=1609362 instret=513512
  PASS    vgatest-1: differs from the golden frame, as it must
  PASS    nyancat-1: differs from the golden frame, as it must
  OK      check-vga
```

### `make check-qr`

```text
  RUN     qrcode-vga.elf: 6 frame(s), cycles=13368058 instret=5300209
  PASS    qr-classic: decodes to https://github.com/sysprog21/ca2026-mycpu
  PASS    qr-color: decodes to https://github.com/sysprog21/ca2026-mycpu
  PASS    qr-dots: decodes to https://github.com/sysprog21/ca2026-mycpu
  PASS    qr-rounded: decodes to https://github.com/sysprog21/ca2026-mycpu
  PASS    qr-gradient: decodes to https://github.com/sysprog21/ca2026-mycpu
  PASS    qr-logo: decodes to https://github.com/sysprog21/ca2026-mycpu
  PASS    qr-classic: equals the golden frame
  PASS    qr-color: equals the golden frame
  PASS    qr-dots: equals the golden frame
  PASS    qr-rounded: equals the golden frame
  PASS    qr-gradient: equals the golden frame
  PASS    qr-logo: equals the golden frame
  MUTANT  QR_MUTANT=1: format information of another mask
  RUN     qrcode-vga.elf: 6 frame(s), cycles=14208062 instret=5652056
  PASS    qr-classic: does not decode, as it must (read: '')
  PASS    qr-color: does not decode, as it must (read: '')
  PASS    qr-dots: does not decode, as it must (read: '')
  PASS    qr-rounded: does not decode, as it must (read: '')
  PASS    qr-gradient: does not decode, as it must (read: '')
  PASS    qr-logo: does not decode, as it must (read: '')
  OK      check-qr
```

### `make check-shell`

```text
  RUN     console on PUTC: exit 5, cycles=16477787 instret=7531539
  PASS    console on PUTC: the session printed the expected text (239 lines)
  RUN     console on the UART: exit 5, cycles=17164906 instret=7915387
  PASS    console on the UART: the session printed the expected text (239 lines)
  PASS    qr-classic: decodes to https://github.com/sysprog21/ca2026-mycpu
  PASS    qr-logo-text: decodes to sysprog21
  PASS    qr-classic: equals the golden frame
  PASS    nyancat-1: equals the golden frame
  OK      check-shell
```

### `make quiz` 與 `make quiz-score`

```text
t5-stall           82.4   base 7, best 8, correct 6
t5-forward         96.3   base 3, best 13, correct 5
t5-earlybranch     96.3   base 3, best 13, correct 5
```

## 2. 效能報告（`make bench` → `build/bench/t5.csv`，`rv32im_zicsr` 代表列）

| variant | benchmark | cycles | instret | CPI | score | `hpm1` | `hpm4` | `hpm5` | `hpm6` | `hpm7` | `hpm8` |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Stall | dhrystone | 588,045 | 243,020 | 2.420 | 483 DMIPS/MHz×1000 | 0 | 118,000 | 87,018 | 43,509 | 96,503 | 28 |
| Forward | dhrystone | 481,545 | 243,020 | 1.982 | 590 DMIPS/MHz×1000 | 0 | 11,500 | 87,018 | 43,509 | 96,503 | 28 |
| EarlyBranch | dhrystone | 441,042 | 243,020 | 1.815 | 645 DMIPS/MHz×1000 | 0 | 35,000 | 23,009 | 43,509 | 96,503 | 28 |
| Forward | duremark | 1,736,373 | 921,133 | 1.885 | 11518 DureMark/MHz×1000 | 0 | 59,183 | 284,066 | 142,033 | 330,135 | 52 |
| EarlyBranch | duremark | 1,686,780 | 921,133 | 1.831 | 11856 DureMark/MHz×1000 | 0 | 163,009 | 130,619 | 142,033 | 330,135 | 58 |
| Forward | qrcode-table-Q | 1,513,644 | 825,486 | 1.834 | – | 133,824 | 56,218 | 217,412 | 108,706 | 171,972 | 34 |
| EarlyBranch | qrcode-table-Q | 1,478,932 | 825,486 | 1.792 | – | 133,824 | 139,760 | 99,156 | 108,706 | 171,972 | 34 |
| Forward+w2 | qrcode-table-Q | 3,018,913 | 825,486 | 3.657 | – | 133,824 | 56,218 | 217,412 | 1,270,071 | 515,916 | 0 |

掛上 AXI4-Lite 匯流排後（`RAM_WAIT=0`），每筆 RAM 讀寫與每次取指 redirect 多 1 拍延遲，使 `Forward` 的 Dhrystone CPI 由 T4 的 `1.405` 升至 `1.982`；當 `RAM_WAIT=2` 時，`qrcode-table-Q` 的 CPI 再翻倍至 `3.657`。

## 3. Bootcamp 答案

沿用 `build/bootcamp.patch`（Module 5 全部 7 個檔案，已通過 `make check-bootcamp`）。

## 4. 練習逐週期解說（兩題代表）

### 4.1 Exercise 5.1 & 5.4：`Axi4LiteMaster` 與 `Axi4LiteReadChannel`
- **設計重點**：Master 在寫入時獨立追蹤 `aw` 與 `w` 的握手（`VALID` 一旦拉高須維持至各自 `READY`），且不得於 `B`/`R` 回覆前接受下一筆請求；Slave 在同步讀取記憶體上，於資料有效的單一週期（`fresh`）直接輸出並同時鎖存到 `kept`，若 `RREADY = 0` 則在後續週期持續輸出 `kept`，兼顧無等待每拍一字與背壓穩定。
- **逐週期行為（`RAM_WAIT=0` 讀取）**：Cycle `t` `AR` 握手 → Cycle `t+1` `fresh = 1`、`RVALID = 1` 輸出記憶體資料；若 `RREADY = 0`，Cycle `t+2` 起由 `kept` 維持相同 `RDATA` 直到 `R` 握手。

**波形節錄（`build/t5-q3/run.vcd`，`python3 notes/PROGRAM/t5-q3-wave.py`，RAM 寫入 1 拍回覆 `BVALID`）**：

```text
RAM address=80001da0 start=3564
3564 master AWREADY/WREADY 1 1 slave AWREADY/WREADY 1 1 BVALID 0 RAM write 1 VGA req 0 1
3565 master AWREADY/WREADY 1 0 slave AWREADY/WREADY 1 1 BVALID 1 RAM write 0 VGA req 0 1
```

### 4.2 Exercise 5.2 / 5.3 & 5.6 / 5.7：`Axi4LiteXbar` 路由與 `Vga` 裝置介面
- **設計重點**：Crossbar 依位址解碼將 `0x20000040` 寫入導向 VGA 的 `MemPortSlave`（無對應位址則回 `DECERR`）；VGA 掃描計數器依 640×480@60Hz 時序產生 `hsync`、`vsync` 與 `visible`，將座標除以 4（160×120 framebuffer，4× 放大）提前一拍查 framebuffer 與 palette 對齊同步讀取延遲。

**波形節錄（`build/t5-q3/run.vcd`，`python3 notes/PROGRAM/t5-q3-wave.py`，VGA palette 寫入經緩衝於 `t+1` 發裝置請求、`t+2` 回覆 `BVALID`）**：

```text
VGA address=20000040 start=5389
5389 master AWREADY/WREADY 1 1 slave AWREADY/WREADY 1 1 BVALID 0 RAM write 0 VGA req 0 1
5390 master AWREADY/WREADY 0 0 slave AWREADY/WREADY 0 0 BVALID 0 RAM write 0 VGA req 1 1
5391 master AWREADY/WREADY 0 0 slave AWREADY/WREADY 1 1 BVALID 1 RAM write 0 VGA req 0 1
```

## 5. 找 Bug 說明（Exercise 5.5：`5-soc/.../Axi4LiteChecker.scala`）

- **症狀與發現方式**：在 `Axi4LiteChecker.scala` 第 87 行，原本寫成：
  ```scala
  val datas_next = datas + io.axi.w.fire - (io.axi.b.valid && datas =/= 0.U)
  ```
  當 Slave 拉高 `BVALID` 但 Master 尚未拉高 `BREADY`（backpressure）時，尚未完成的 `B` 回應在多個週期內被重複扣除 `datas`（或提前歸零），使協定檢查器在 `Axi4LiteCheckerSpec` 的背壓測試中誤報未對應的 `B` 回應或 `datas` 計數失真。
- **修正與理由**：改為 `val datas_next = datas + io.axi.w.fire - (b_fire && datas =/= 0.U)`。依 AXI4-Lite 規範，一筆寫入資料（`W`）只有在 `BVALID && BREADY`（`b_fire`）真正握手時才算完成回覆，不能只看 `BVALID`。

## 6. 報告問題摘要（詳見 `notes/t5-q{1,2,3}.md`）

| 問題 | 預測 commit | 量測 commit |
|---|---|---|
| T5 Q1 | `f009929` | `da1982f` |
| T5 Q2 | `f009929` | `da1982f` |
| T5 Q3 | `f009929` | `da1982f` |

- **Q1（[t5-q1.md](t5-q1.md)）**：`qrcode-table-Q`（`RAM_WAIT=0`）從 T4 到 T5，`Forward` 增加 `280,678` cycles（`1,232,990 → 1,513,668`，精確等於 `hpm6 = 108,706` + `hpm7 = 171,972`）；`EarlyBranch` 增加 `271,127` cycles（`1,207,827 → 1,478,954`，因 `hpm5` 減少 `9,550`、`hpm8` 減少 `1`：`35 → 34`）。短波形確認 `AR → R` 為 1 拍、redirect 丟棄舊路徑回應（`dropping=1`）占 1 拍。
- **Q2（[t5-q2.md](t5-q2.md)）**：`RAM_WAIT=2`（`Forward`）實測 `hpm_cycles = 3,018,943`（CPI `3.657`），`hpm7` 精確增加 `2 × 171,972 = 343,944`（`171,972 → 515,916`），`hpm6` 增至 `1,270,071`，`hpm8` 歸 `0`；波形實測取指與資料讀取 `AR → R` 間隔皆為 **3 cycles**。
- **Q3（[t5-q3.md](t5-q3.md)）**：256 次 store 實測：Control `1,544`（`hpm7=0`）、RAM `1,800`（`hpm7=256`，+1 cycle/store）、VGA palette `2,056`（`hpm7=512`，+2 cycles/store）。波形確認 RAM `BVALID` 在 `t+1`（`3564 → 3565`），VGA 經 `MemPortSlave` 緩衝與裝置請求，`BVALID` 在 `t+2`（`5389 → 5391`）。
