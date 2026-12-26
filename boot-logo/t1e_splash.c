/* t1e_splash: ekrani siyaha boyar, ortasina CyberVisir logosunu basar.
 * Kullanim: t1e_splash <logo.rgb> [/dev/graphics/fb0]
 * Hicbir bolume yazmaz. Hata olursa sessizce cikar, acilisi durdurmaz.
 * Deneme: t1e_splash logo.rgb cikti.raw 1920 1200  (ekran yerine dosyaya) */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/ioctl.h>
#include <sys/mman.h>

/* linux/fb.h yerine (derleme imajinda yok); i386 cekirdek ABI'si */
#define FBIOGET_VSCREENINFO 0x4600
#define FBIOGET_FSCREENINFO 0x4602
#define FBIOPAN_DISPLAY     0x4606
struct fb_bitfield { uint32_t offset, length, msb_right; };
struct fb_fix_screeninfo {
    char id[16]; unsigned long smem_start; uint32_t smem_len, type, type_aux, visual;
    uint16_t xpanstep, ypanstep, ywrapstep; uint32_t line_length;
    unsigned long mmio_start; uint32_t mmio_len, accel; uint16_t capabilities, reserved[2];
};
struct fb_var_screeninfo {
    uint32_t xres, yres, xres_virtual, yres_virtual, xoffset, yoffset, bits_per_pixel, grayscale;
    struct fb_bitfield red, green, blue, transp;
    uint32_t nonstd, activate, height, width, accel_flags, pixclock, left_margin, right_margin,
             upper_margin, lower_margin, hsync_len, vsync_len, sync, vmode, rotate, colorspace, reserved[4];
};
_Static_assert(sizeof(struct fb_fix_screeninfo) == 68, "fix ABI");
_Static_assert(sizeof(struct fb_var_screeninfo) == 160, "var ABI");

int main(int argc, char **argv) {
    if (argc < 2) return 1;
    const char *dev = argc > 2 ? argv[2] : "/dev/graphics/fb0";
    alarm(3); /* ekran surucusu takilirsa acilisi bekletme */

    int lf = open(argv[1], O_RDONLY);
    uint8_t hd[12];
    if (lf < 0 || read(lf, hd, 12) != 12 || memcmp(hd, "CVS1", 4)) return 2;
    uint32_t lw, lh;
    memcpy(&lw, hd + 4, 4); memcpy(&lh, hd + 8, 4);
    if (!lw || !lh || lw > 4096 || lh > 4096) return 3;
    size_t ls = (size_t)lw * lh * 3, got = 0;
    uint8_t *img = malloc(ls);
    if (!img) return 4;
    while (got < ls) {
        ssize_t r = read(lf, img + got, ls - got);
        if (r <= 0) return 5;
        got += r;
    }

    struct fb_var_screeninfo v; struct fb_fix_screeninfo f;
    memset(&v, 0, sizeof v); memset(&f, 0, sizeof f);
    int test = argc > 4;
    int fd = open(dev, test ? O_RDWR | O_CREAT | O_TRUNC : O_RDWR, 0644);
    if (fd < 0) return 6;
    if (test) {
        v.xres = atoi(argv[3]); v.yres = atoi(argv[4]); v.bits_per_pixel = 32;
        v.red.offset = 16; v.green.offset = 8; v.blue.offset = 0;
        f.line_length = v.xres * 4; f.smem_len = f.line_length * v.yres;
        if (ftruncate(fd, f.smem_len)) return 7;
    } else if (ioctl(fd, FBIOGET_VSCREENINFO, &v) || ioctl(fd, FBIOGET_FSCREENINFO, &f)) return 7;
    if (v.bits_per_pixel != 32 || v.xres < lw || v.yres < lh || f.line_length < v.xres * 4) return 8;

    size_t len = (size_t)f.line_length * v.yres;
    off_t base = (off_t)v.yoffset * f.line_length;
    uint8_t *buf = calloc(1, len);
    if (!buf) return 9;
    uint32_t x0 = (v.xres - lw) / 2, y0 = (v.yres - lh) / 2;
    for (uint32_t y = 0; y < v.yres; y++) {
        uint32_t *o = (uint32_t *)(buf + (size_t)y * f.line_length);
        for (uint32_t x = 0; x < v.xres; x++) {
            uint32_t r = 0, g = 0, b = 0;
            if (y >= y0 && y < y0 + lh && x >= x0 && x < x0 + lw) {
                const uint8_t *s = img + ((size_t)(y - y0) * lw + (x - x0)) * 3;
                r = s[0]; g = s[1]; b = s[2];
            }
            o[x] = 0xff000000u | r << v.red.offset | g << v.green.offset | b << v.blue.offset;
        }
    }
    void *m = mmap(NULL, base + len, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if (m != MAP_FAILED) memcpy((uint8_t *)m + base, buf, len);
    else if (pwrite(fd, buf, len, base) != (ssize_t)len) return 10;
    if (!test) ioctl(fd, FBIOPAN_DISPLAY, &v);
    return 0;
}
