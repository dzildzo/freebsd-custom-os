/*
 * FreeBSD Custom Bootloader - Stage1
 * For legacy hardware (BIOS mode)
 */

#include <stdint.h>
#include <stddef.h>

#define BOOTLOADER_MAGIC 0x1BADF00D
#define KERNEL_LOAD_ADDR 0x100000
#define PAGE_SIZE 4096

struct boot_info {
    uint32_t magic;
    uint32_t kernel_size;
    uint32_t ramdisk_size;
    uint64_t kernel_entry;
    char cmdline[256];
};

/* Assembly entry point */
asm(
".global _start\n"
".text\n"
"_start:\n"
"   mov $0x7c00, %esp\n"
"   call bootloader_main\n"
"   hlt\n"
".section .boot_sig, \"awx\"\n"
"   .word 0xAA55\n"
);

void *memcpy(void *dest, const void *src, size_t n) {
    char *d = dest;
    const char *s = src;
    while (n--) *d++ = *s++;
    return dest;
}

void *memset(void *s, int c, size_t n) {
    char *p = s;
    while (n--) *p++ = c;
    return s;
}

static inline void outb(uint16_t port, uint8_t val) {
    asm volatile("outb %0, %1" : : "a"(val), "Nd"(port));
}

void boot_print(const char *s) {
    while (*s) {
        outb(0x3D4, 0x0F);
        outb(0x3D5, *s++);
    }
}

void load_kernel(void) {
    /* FreeBSD loader protocol - call /boot/loader */
    asm volatile(
        "mov $0x100000, %%eax\n"
        "mov %%eax, %%cr0\n"
        "jmp $0x8, $0x100000\n"
        ::: "eax"
    );
}

void bootloader_main(void) {
    /* Disable interrupts */
    asm volatile("cli");
    
    /* Enable A20 line */
    outb(0x92, 0x02);
    
    /* Load kernel from disk */
    load_kernel();
    
    /* Should not reach here */
    for(;;);
}