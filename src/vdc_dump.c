#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>
#include <sys/ioctl.h>

#define INTEL_SCU_IPC_REGISTER_READ  0
#define INTEL_SCU_IPC_REGISTER_WRITE 1

struct scu_ipc_data {
    uint32_t count;
    uint16_t addr[5];
    uint8_t  data[5];
    uint8_t  mask;
};

static void dump_range(volatile uint32_t *mmio, const char *name, uint32_t start, uint32_t end) {
    printf("=== %s (0x%05x..0x%05x) ===\n", name, start, end);
    for (uint32_t off = start; off <= end; off += 4) {
        uint32_t v = mmio[off / 4];
        if (v != 0) {
            printf("  [0x%05x] = 0x%08x\n", off, v);
        }
    }
}

static int pmic_rw(int write, uint16_t reg, uint8_t *val) {
    int fd = open("/dev/mid_ipc", O_RDWR);
    if (fd < 0) return -1;
    struct scu_ipc_data d;
    memset(&d, 0, sizeof(d));
    d.count = 1;
    d.addr[0] = reg;
    if (write) d.data[0] = *val;
    int rc = ioctl(fd, write ? INTEL_SCU_IPC_REGISTER_WRITE : INTEL_SCU_IPC_REGISTER_READ, &d);
    if (!write && rc == 0) *val = d.data[0];
    close(fd);
    return rc;
}

int main(int argc, char **argv) {
    if (argc == 4 && strcmp(argv[1], "--pmic") == 0) {
        uint16_t reg = (uint16_t)strtoul(argv[2], NULL, 0);
        uint8_t val = (uint8_t)strtoul(argv[3], NULL, 0);
        uint8_t before = 0, after = 0;
        pmic_rw(0, reg, &before);
        int rc = pmic_rw(1, reg, &val);
        pmic_rw(0, reg, &after);
        printf("PMIC WRITE [0x%02x]: 0x%02x -> 0x%02x (rc=%d, readback=0x%02x)\n",
               reg, before, val, rc, after);
        return 0;
    }

    int fd = open("/sys/bus/pci/devices/0000:00:02.0/resource0", O_RDWR | O_SYNC);
    if (fd < 0) {
        perror("open resource0");
        return 1;
    }
    volatile uint32_t *mmio = mmap(NULL, 0x100000, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if (mmio == MAP_FAILED) {
        perror("mmap");
        close(fd);
        return 1;
    }

    if (argc == 2) {
        uint32_t off = (uint32_t)strtoul(argv[1], NULL, 0);
        printf("READ [0x%05x] = 0x%08x\n", off, mmio[off / 4]);
        munmap((void *)mmio, 0x100000);
        close(fd);
        return 0;
    }

    if (argc == 3) {
        uint32_t off = (uint32_t)strtoul(argv[1], NULL, 0);
        uint32_t val = (uint32_t)strtoul(argv[2], NULL, 0);
        uint32_t old = mmio[off / 4];
        mmio[off / 4] = val;
        uint32_t rb = mmio[off / 4];
        printf("WRITE [0x%05x]: 0x%08x -> 0x%08x (readback 0x%08x)\n", off, old, val, rb);
        munmap((void *)mmio, 0x100000);
        close(fd);
        return 0;
    }

    printf("=== DPLL_A / FPA0 ===\n");
    printf("  [0x0f014] = 0x%08x\n", mmio[0x0f014 / 4]);
    printf("  [0x0f040] = 0x%08x\n", mmio[0x0f040 / 4]);

    dump_range(mmio, "MIPI_DSI_A",      0x0b000, 0x0b120);
    dump_range(mmio, "PIPEA_TIMING",    0x60000, 0x60090);
    dump_range(mmio, "MIPI_PORT_PFIT",  0x61180, 0x61270);
    dump_range(mmio, "PIPEA_CONF_FIFO", 0x70000, 0x701a0);
    printf("  [0x71400] = 0x%08x\n", mmio[0x71400 / 4]);

    printf("=== PMIC PWM REGS ===\n");
    uint16_t pregs[] = { 0x38, 0x61, 0x62, 0x67 };
    for (size_t i = 0; i < sizeof(pregs)/sizeof(pregs[0]); i++) {
        uint8_t v = 0;
        int rc = pmic_rw(0, pregs[i], &v);
        printf("  PMIC[0x%02x] = 0x%02x (rc=%d)\n", pregs[i], v, rc);
    }

    munmap((void *)mmio, 0x100000);
    close(fd);
    return 0;
}
