#!/usr/bin/env python3
"""Q1 prediction model: an RV32I ISS with CPI = 1 (the T1 core) and a cycle model of
mycpu.common.Uart (8-entry Queue TX FIFO + bootcamp riscv.UartTx(divider)).
Usage: q1model.py <elf> [divider]   (divider 0 = SimCtrl console build, no UART)
"""
import struct, sys

def load_elf(path):
    data = open(path, 'rb').read()
    assert data[:4] == b'\x7fELF'
    entry, phoff = struct.unpack_from('<II', data, 0x18)
    phentsize, phnum = struct.unpack_from('<HH', data, 0x2a)
    mem = {}
    for i in range(phnum):
        p_type, off, vaddr, paddr, filesz, memsz = struct.unpack_from('<IIIIII', data, phoff + i * phentsize)
        if p_type != 1:
            continue
        seg = data[off:off + filesz] + b'\0' * (memsz - filesz)
        for j, b in enumerate(seg):
            mem[paddr + j] = b
    return entry, mem

def sx(v, bits):
    v &= (1 << bits) - 1
    return v - (1 << bits) if v >> (bits - 1) else v

class Uart:
    def __init__(self, d):
        self.d, self.cnt, self.left, self.count = d, 0, 0, 0
        self.out = []
    def tx_ready(self):
        return self.cnt < 8
    def step(self, enq):  # clock edge at the end of a cycle; enq = byte pushed this cycle or None
        busy = self.left != 0
        deq = self.cnt > 0 and not busy
        if enq is not None:
            assert self.cnt < 8, 'held write: the program never does this'
            self.cnt += 1
        if deq:
            self.cnt -= 1
            self.left, self.count = 10, self.d - 1
        elif busy:
            if self.count == 0:
                self.left -= 1
                self.count = self.d - 1
            else:
                self.count -= 1

def run(path, divider):
    pc, mem = load_elf(path)
    x = [0] * 32
    uart = Uart(divider) if divider else None
    out, cycle, polls = [], 0, 0
    def rd(a, n):
        if 0x10000000 <= a < 0x10002000:
            if a == 0x10000008:
                return 1 if uart.tx_ready() else 0
            return 0
        return sum(mem.get(a + i, 0) << (8 * i) for i in range(n))
    while True:
        enq = None
        ins = rd(pc, 4)
        op, rd_, f3, rs1, rs2, f7 = ins & 0x7f, (ins >> 7) & 31, (ins >> 12) & 7, (ins >> 15) & 31, (ins >> 20) & 31, ins >> 25
        a, b = x[rs1], x[rs2]
        ii = sx(ins >> 20, 12)
        npc = (pc + 4) & 0xffffffff
        res = None
        if op == 0x37: res = ins & 0xfffff000
        elif op == 0x17: res = (pc + (ins & 0xfffff000)) & 0xffffffff
        elif op == 0x6f:
            imm = sx(((ins >> 31) << 20) | (((ins >> 12) & 0xff) << 12) | (((ins >> 20) & 1) << 11) | (((ins >> 21) & 0x3ff) << 1), 21)
            res, npc = npc, (pc + imm) & 0xffffffff
        elif op == 0x67:
            res, npc = npc, (a + ii) & 0xfffffffe
        elif op == 0x63:
            imm = sx(((ins >> 31) << 12) | (((ins >> 7) & 1) << 11) | (((ins >> 25) & 0x3f) << 5) | (((ins >> 8) & 0xf) << 1), 13)
            sa, sb = sx(a, 32), sx(b, 32)
            t = {0: a == b, 1: a != b, 4: sa < sb, 5: sa >= sb, 6: a < b, 7: a >= b}[f3]
            if t: npc = (pc + imm) & 0xffffffff
        elif op == 0x03:
            addr = (a + ii) & 0xffffffff
            v = rd(addr, [1, 2, 4, 0, 1, 2][f3])
            res = {0: sx(v, 8) & 0xffffffff, 1: sx(v, 16) & 0xffffffff, 2: v, 4: v, 5: v}[f3]
            if addr == 0x10000008: polls += 1
        elif op == 0x23:
            addr = (a + sx(((ins >> 25) << 5) | ((ins >> 7) & 31), 12)) & 0xffffffff
            n = [1, 2, 4][f3]
            if addr == 0x10001004: out.append(b & 0xff)
            elif addr == 0x10001000:
                cycle += 1
                return cycle, out, polls, b & 0xff
            elif addr == 0x10000000: enq = b & 0xff; out.append(enq)
            elif 0x10000000 <= addr < 0x10002000: pass
            else:
                for i in range(n): mem[addr + i] = (b >> (8 * i)) & 0xff
        elif op in (0x13, 0x33):
            bb = ii if op == 0x13 else b
            sh = bb & 31
            if f3 == 0: res = a - bb if (op == 0x33 and f7 == 0x20) else a + bb
            elif f3 == 1: res = a << sh
            elif f3 == 2: res = int(sx(a, 32) < sx(bb, 32))
            elif f3 == 3: res = int(a < (bb & 0xffffffff))
            elif f3 == 4: res = a ^ bb
            elif f3 == 5: res = (sx(a, 32) >> sh) if (ins >> 30) & 1 else a >> sh
            elif f3 == 6: res = a | bb
            elif f3 == 7: res = a & bb
            if op == 0x33 and f7 == 1: raise Exception('M ext at %x' % pc)
            res &= 0xffffffff
        elif op == 0x0f: pass
        elif op == 0x73: raise Exception('system insn at %x' % pc)
        else: raise Exception('illegal %08x at %x' % (ins, pc))
        if res is not None and rd_: x[rd_] = res & 0xffffffff
        if uart: uart.step(enq)
        cycle += 1
        pc = npc

if __name__ == '__main__':
    d = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    cyc, out, polls, code = run(sys.argv[1], d)
    nb = len(out)
    print(f'divider={d} cycles=instret={cyc} bytes={nb} status_reads={polls} '
          f'extra_polls={polls - nb if d else 0} exit={code}')
    if len(sys.argv) > 3: sys.stdout.write(bytes(out).decode())
