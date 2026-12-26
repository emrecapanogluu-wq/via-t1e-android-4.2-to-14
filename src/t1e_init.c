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
#include <sys/sysmacros.h>

#define LOOP_SET_FD        0x4C00
#define LOOP_SET_STATUS64  0x4C04
#define LO_FLAGS_READ_ONLY 1
#define LO_NAME_SIZE       64
#define LO_KEY_SIZE        32

struct loop_info64 {
    uint64_t lo_device;
    uint64_t lo_inode;
    uint64_t lo_rdevice;
    uint64_t lo_offset;
    uint64_t lo_sizelimit;
    uint32_t lo_number;
    uint32_t lo_encrypt_type;
    uint32_t lo_encrypt_key_size;
    uint32_t lo_flags;
    uint8_t  lo_file_name[LO_NAME_SIZE];
    uint8_t  lo_crypt_name[LO_NAME_SIZE];
    uint8_t  lo_encrypt_key[LO_KEY_SIZE];
    uint64_t lo_init[2];
};

static int g_kmsg_fd = -1;

static void klog(const char *fmt, ...) {
    if (g_kmsg_fd < 0) return;
    char buf[512];
    va_list ap;
    va_start(ap, fmt);
    int n = vsnprintf(buf, sizeof(buf) - 2, fmt, ap);
    va_end(ap);
    if (n > 0) {
        if (buf[n - 1] != '\n') buf[n++] = '\n';
        buf[n] = '\0';
        (void)write(g_kmsg_fd, buf, n);
    }
}

static void rewrite_fstab(void) {
    FILE *f = fopen("/fstab.redhookbay", "r");
    if (!f) return;
    FILE *out = fopen("/fstab.redhookbay.new", "w");
    if (!out) { fclose(f); return; }

    char line[1024];
    const char *old_sys = "/dev/block/pci/pci0000:00/0000:00:01.0/by-name/system";
    while (fgets(line, sizeof(line), f)) {
        char *pos = strstr(line, old_sys);
        if (pos) {
            fprintf(out, "/dev/block/loop0%s", pos + strlen(old_sys));
            continue;
        }
        fputs(line, out);
    }
    fclose(f);
    fclose(out);
    chmod("/fstab.redhookbay.new", 0640);
    rename("/fstab.redhookbay.new", "/fstab.redhookbay");
}

int main(int argc, char **argv) {
    /* Pass any subcommand invocation (e.g. ueventd / second_stage) directly to /init.real */
    if (argc > 1) {
        execv("/init.real", argv);
        return 1;
    }

    mkdir("/.t1e_dev", 0700);
    mkdir("/.t1e_mnt", 0700);
    mknod("/.t1e_dev/kmsg", S_IFCHR | 0600, makedev(1, 11));
    mknod("/.t1e_dev/loop0", S_IFBLK | 0600, makedev(7, 0));
    mknod("/.t1e_dev/mmcblk0p8", S_IFBLK | 0600, makedev(179, 8));

    g_kmsg_fd = open("/.t1e_dev/kmsg", O_WRONLY);
    klog("<6>t1e_init: starting zero-fork SquashFS loop0 setup");

    for (int i = 0; i < 50; i++) {
        int tfd = open("/.t1e_dev/mmcblk0p8", O_RDONLY);
        if (tfd >= 0) { close(tfd); break; }
        usleep(100000);
    }

    if (mount("/.t1e_dev/mmcblk0p8", "/.t1e_mnt", "ext4", MS_RDONLY | MS_NOATIME, NULL) == 0) {
        int sqfs_fd = open("/.t1e_mnt/a14/system.sqfs", O_RDONLY);
        if (sqfs_fd >= 0) {
            int lfd = open("/.t1e_dev/loop0", O_RDWR);
            if (lfd >= 0) {
                if (ioctl(lfd, LOOP_SET_FD, sqfs_fd) == 0) {
                    struct loop_info64 li;
                    memset(&li, 0, sizeof(li));
                    li.lo_flags = LO_FLAGS_READ_ONLY;
                    strncpy((char *)li.lo_file_name, "system.sqfs", LO_NAME_SIZE - 1);
                    (void)ioctl(lfd, LOOP_SET_STATUS64, &li);
                    rewrite_fstab();
                    klog("<6>t1e_init: attached /a14/system.sqfs to /dev/block/loop0 read-only");
                } else {
                    klog("<3>t1e_init: LOOP_SET_FD failed errno=%d", errno);
                }
                close(lfd);
            }
            close(sqfs_fd);
        } else {
            klog("<3>t1e_init: /a14/system.sqfs open failed errno=%d", errno);
        }
        umount2("/.t1e_mnt", MNT_DETACH);
    } else {
        klog("<3>t1e_init: mount mmcblk0p8 failed errno=%d", errno);
    }

    /* Leave ZERO extra files, directories, or mountpoints in / so SwitchRoot succeeds 100% cleanly */
    unlink("/.t1e_dev/kmsg");
    unlink("/.t1e_dev/loop0");
    unlink("/.t1e_dev/mmcblk0p8");
    rmdir("/.t1e_dev");
    rmdir("/.t1e_mnt");

    klog("<6>t1e_init: handing off cleanly to /init.real");
    if (g_kmsg_fd >= 0) close(g_kmsg_fd);

    execv("/init.real", argv);
    return 1;
}
