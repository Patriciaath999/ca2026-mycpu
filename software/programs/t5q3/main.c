// SPDX-License-Identifier: MIT
#include <mmio.h>
#include <stdint.h>
#include <stdio.h>

struct result {
    uint32_t cycles;
    uint32_t d_wait;
};

extern void measure_store(volatile uint32_t *address, struct result *result);
extern void measure_control(struct result *result);

static volatile uint32_t ram_word;

int main(void)
{
    struct result ram, vga, control;
    uint32_t event = HPM_EVENT_DATA_WAIT;
    __asm__ volatile("csrw mhpmevent9, %0" : : "r"(event) : "memory");
    measure_control(&control);
    measure_store(&ram_word, &ram);
    measure_store((volatile uint32_t *) 0x20000040u, &vga);
    printf("control cycles=%lu hpm7=%lu\n", control.cycles, control.d_wait);
    printf("ram cycles=%lu hpm7=%lu\n", ram.cycles, ram.d_wait);
    printf("vga cycles=%lu hpm7=%lu\n", vga.cycles, vga.d_wait);
    return 0;
}
