// SPDX-License-Identifier: MIT
#include <stdint.h>

static uint32_t destination[2];

int main(void)
{
#if defined(__riscv_mul)
    __asm__ volatile(
        "mv t2, %0\n"
        "li t1, 7\n"
        "li t0, 100\n"
        "1:\n"
        "mul a1, t1, t1\n"
        "sw a1, 4(t2)\n"
        "addi t0, t0, -1\n"
        "bne t0, zero, 1b\n"
        :
        : "r"(destination)
        : "t0", "t1", "t2", "a1", "memory");
#else
    // The manifest builds every user program for rv32i_zicsr too. Keep that
    // build legal; the T4 experiment itself runs on the M-capable core.
    for (volatile uint32_t i = 0; i < 100; ++i)
        destination[1] = 7u * 7u;
#endif
    return destination[1] != 49;
}
