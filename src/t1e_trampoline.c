#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdarg.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/mount.h>
#include <sys/ioctl.h>
#include <sys/wait.h>

#ifndef _IOC_READ
#define _IOC_READ 2U
#endif
#define EVIOCGKEY_LEN(len) ((_IOC_READ << 30) | (((len) & 0x3fff) << 16) | ('E' << 8) | 0x18)
#define KEY_VOLUMEDOWN 114
#define KEY_VOLUMEUP   115

static void klog(const char *fmt, ...) {
    int fd = open("/dev/kmsg", O_WRONLY);
    if (fd < 0) return;
    char buf[512];
    va_list ap;
    va_start(ap, fmt);
    int n = vsnprintf(buf, sizeof(buf) - 2, fmt, ap);
    va_end(ap);
    if (n > 0) {
        if (buf[n - 1] != '\n') buf[n++] = '\n';
        buf[n] = '\0';
        (void)write(fd, buf, n);
    }
    close(fd);
}

static int write_sysfs(const char *path, const char *val) {
    int fd = open(path, O_WRONLY);
    if (fd < 0) return -1;
    ssize_t n = write(fd, val, strlen(val));
    close(fd);
    return (n > 0) ? 0 : -1;
}

static int test_bit(int bit, const uint8_t *arr) {
    return (arr[bit / 8] >> (bit % 8)) & 1;
}

static void check_buttons(int *vol_up, int *vol_down) {
    *vol_up = 0;
    *vol_down = 0;
    for (int i = 0; i < 8; i++) {
        char path[64];
        snprintf(path, sizeof(path), "/dev/input/event%d", i);
        int fd = open(path, O_RDONLY);
        if (fd < 0) continue;
        uint8_t keys[96];
        memset(keys, 0, sizeof(keys));
        if (ioctl(fd, EVIOCGKEY_LEN(sizeof(keys)), keys) >= 0) {
            if (test_bit(KEY_VOLUMEUP, keys)) *vol_up = 1;
            if (test_bit(KEY_VOLUMEDOWN, keys)) *vol_down = 1;
        }
        close(fd);
    }
}

static void spawn_stock_adb_rescue(void) {
    if (fork() == 0) {
        setsid();
        sleep(5);
        write_sysfs("/sys/class/android_usb/android0/enable", "0");
        write_sysfs("/sys/class/android_usb/android0/idVendor", "8087");
        write_sysfs("/sys/class/android_usb/android0/idProduct", "0a16");
        write_sysfs("/sys/class/android_usb/android0/functions", "mtp,adb");
        write_sysfs("/sys/class/android_usb/android0/enable", "1");
        if (fork() == 0) {
            char *a[] = { "/system/bin/setprop", "sys.usb.config", "mtp,adb", NULL };
            execv("/system/bin/setprop", a);
            _exit(0);
        }
        char *adbd[] = { "/sbin/adbd", NULL };
        execv("/sbin/adbd", adbd);
        _exit(0);
    }
}

static void fallback_e2fsck(int is_e2fsck, char **argv) {
    int fd = open("/dev/.t1e_skip_kexec", O_WRONLY | O_CREAT | O_TRUNC, 0600);
    if (fd >= 0) close(fd);
    if (is_e2fsck) {
        execv("/system/bin/e2fsck.real", argv);
    }
    _exit(0);
}

int main(int argc, char **argv) {
    int is_e2fsck = (argc > 0 && argv[0] && strstr(argv[0], "e2fsck") != NULL);

    if (access("/dev/.t1e_skip_kexec", F_OK) == 0) {
        if (is_e2fsck) execv("/system/bin/e2fsck.real", argv);
        return 0;
    }

    char cmdline[2048];
    memset(cmdline, 0, sizeof(cmdline));
    int cfd = open("/proc/cmdline", O_RDONLY);
    if (cfd >= 0) {
        (void)read(cfd, cmdline, sizeof(cmdline) - 1);
        close(cfd);
    }

    if (strstr(cmdline, "androidboot.mode=charger") != NULL) {
        klog("<6>t1e_trampoline: charger mode detected, staying on stock");
        fallback_e2fsck(is_e2fsck, argv);
        return 0;
    }

    int vol_up = 0, vol_down = 0;
    check_buttons(&vol_up, &vol_down);

    if (vol_up || access("/factory/.skip_kexec", F_OK) == 0) {
        klog("<6>t1e_trampoline: Vol+ or .skip_kexec detected, entering stock rescue ADB");
        spawn_stock_adb_rescue();
        fallback_e2fsck(is_e2fsck, argv);
        return 0;
    }

    const char *bzimage = "/system/a14/bzImage";
    const char *initrd = vol_down ? "/system/a14/recovery-ramdisk.img"
                                  : "/system/a14/ramdisk.img";

    if (access(bzimage, R_OK) != 0 || access(initrd, R_OK) != 0 || access("/system/xbin/kexec", X_OK) != 0) {
        klog("<3>t1e_trampoline: missing a14 boot files, falling back to stock");
        spawn_stock_adb_rescue();
        fallback_e2fsck(is_e2fsck, argv);
        return 0;
    }

    /* Proven Flash-1 transition: let stock 3.4.34 early_suspend settle async drivers before kexec */
    klog("<6>t1e_trampoline: settling stock drivers via early_suspend (vol_down=%d)", vol_down);
    write_sysfs("/sys/power/wake_lock", "t1e_kexec");
    write_sysfs("/sys/power/state", "mem");

    pid_t wp = fork();
    if (wp == 0) {
        alarm(3);
        int sfd = open("/sys/power/wait_for_fb_sleep", O_RDONLY);
        if (sfd >= 0) {
            char b[16];
            (void)read(sfd, b, sizeof(b));
            close(sfd);
        } else {
            sleep(2);
        }
        _exit(0);
    } else if (wp > 0) {
        int wst = 0;
        waitpid(wp, &wst, 0);
    }
    usleep(1200000);

    const char *new_cmd =
        "init=/init pci=noearly loglevel=7 hsu_dma=7 "
        "androidboot.bootmedia=sdcard androidboot.hardware=redhookbay "
        "androidboot.selinux=permissive watchdog.watchdog_thresh=60 "
        "androidboot.spid=0000:0000:ffff:0002:8000:0019 "
        "androidboot.serialno=XXXXXXXXXXX "
        "ip=50.0.0.2:50.0.0.1::255.255.255.0::usb0:on "
        "vmalloc=172M bootboost=1 panic=5";

    char initrd_arg[128];
    char cmd_arg[1024];
    snprintf(initrd_arg, sizeof(initrd_arg), "--initrd=%s", initrd);
    snprintf(cmd_arg, sizeof(cmd_arg), "--command-line=%s", new_cmd);

    klog("<6>t1e_trampoline: loading %s + %s (vol_down=%d)", bzimage, initrd, vol_down);
    pid_t kp = fork();
    if (kp == 0) {
        char *kargs[] = { "/system/xbin/kexec", "-l", (char *)bzimage, initrd_arg, cmd_arg, NULL };
        execv("/system/xbin/kexec", kargs);
        _exit(127);
    }

    int kst = 0;
    waitpid(kp, &kst, 0);
    if (!WIFEXITED(kst) || WEXITSTATUS(kst) != 0) {
        klog("<3>t1e_trampoline: kexec -l failed (status=0x%x)", kst);
        write_sysfs("/sys/class/backlight/psb-bl/brightness", "100");
        spawn_stock_adb_rescue();
        fallback_e2fsck(is_e2fsck, argv);
        return 0;
    }

    sync();
    (void)mount(NULL, "/factory", NULL, MS_REMOUNT | MS_RDONLY, NULL);
    (void)mount(NULL, "/system", NULL, MS_REMOUNT | MS_RDONLY, NULL);
    sync();

    klog("<6>t1e_trampoline: executing instant kexec -e");
    char *eargs[] = { "/system/xbin/kexec", "-e", NULL };
    execv("/system/xbin/kexec", eargs);

    write_sysfs("/sys/class/backlight/psb-bl/brightness", "100");
    spawn_stock_adb_rescue();
    fallback_e2fsck(is_e2fsck, argv);
    return 0;
}
