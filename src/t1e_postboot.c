#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdarg.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>
#include <dirent.h>
#include <signal.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/mount.h>
#include <sys/xattr.h>
#include <sys/wait.h>

static void klog(const char *fmt, ...) {
    int fd = open("/dev/kmsg", O_WRONLY);
    if (fd < 0) return;
    char buf[512];
    va_list ap;
    va_start(ap, fmt);
    int n = vsnprintf(buf, sizeof(buf) - 2, fmt, ap);
    va_end(ap);
    if (n > 0) {
        if ((size_t)n >= sizeof(buf) - 2) n = sizeof(buf) - 3;
        if (buf[n - 1] != '\n') buf[n++] = '\n';
        buf[n] = '\0';
        (void)write(fd, buf, n);
    }
    close(fd);
}

/* Diagnostic builds leave panel power, CPU limits, swap and animations
 * at ROM defaults. A successful write cannot demonstrate display stability. */
static int run_cmd_wait(char *const argv[]) {
    pid_t p = fork();
    if (p < 0) return -1;
    if (p == 0) {
        execv(argv[0], argv);
        _exit(127);
    }
    int st;
    while (waitpid(p, &st, 0) < 0)
        if (errno != EINTR) return -1;
    return WIFEXITED(st) ? WEXITSTATUS(st) : -1;
}

static int run_setprop(const char *k, const char *v) {
    char *args[] = { "/system/bin/setprop", (char *)k, (char *)v, NULL };
    return run_cmd_wait(args);
}

static void get_prop(const char *k, char *out, size_t out_sz) {
    out[0] = '\0';
    int pfd[2];
    if (pipe(pfd) != 0) return;
    pid_t p = fork();
    if (p == 0) {
        close(pfd[0]);
        dup2(pfd[1], STDOUT_FILENO);
        close(pfd[1]);
        char *args[] = { "/system/bin/getprop", (char *)k, NULL };
        execv("/system/bin/getprop", args);
        _exit(127);
    }
    close(pfd[1]);
    if (p > 0) {
        ssize_t n = read(pfd[0], out, out_sz - 1);
        if (n > 0) {
            out[n] = '\0';
            while (n > 0 && (out[n - 1] == '\n' || out[n - 1] == '\r')) out[--n] = '\0';
        }
        int st = 0;
        waitpid(p, &st, 0);
    }
    close(pfd[0]);
}

static int copy_file(const char *src, const char *dst, mode_t mode, const char *selinux_ctx) {
    int in_fd = open(src, O_RDONLY);
    if (in_fd < 0) return -1;
    int out_fd = open(dst, O_WRONLY | O_CREAT | O_TRUNC, mode);
    if (out_fd < 0) { close(in_fd); return -1; }
    char buf[16384];
    ssize_t r;
    while ((r = read(in_fd, buf, sizeof(buf))) > 0) {
        ssize_t off = 0;
        while (off < r) {
            ssize_t w = write(out_fd, buf + off, r - off);
            if (w <= 0) { close(in_fd); close(out_fd); return -1; }
            off += w;
        }
    }
    fchmod(out_fd, mode);
    if (selinux_ctx) {
        (void)fsetxattr(out_fd, "security.selinux", selinux_ctx, strlen(selinux_ctx) + 1, 0);
    }
    close(in_fd);
    close(out_fd);
    return 0;
}

static void kill_running_adbd(void) {
    DIR *d = opendir("/proc");
    if (!d) return;
    struct dirent *de;
    while ((de = readdir(d)) != NULL) {
        if (de->d_name[0] < '1' || de->d_name[0] > '9') continue;
        int pid = atoi(de->d_name);
        if (pid <= 1 || pid == getpid()) continue;
        char cpath[64], comm[32];
        snprintf(cpath, sizeof(cpath), "/proc/%d/comm", pid);
        int fd = open(cpath, O_RDONLY);
        if (fd >= 0) {
            ssize_t n = read(fd, comm, sizeof(comm) - 1);
            close(fd);
            if (n > 0) {
                comm[n] = '\0';
                if (strncmp(comm, "adbd", 4) == 0 && (comm[4] == '\n' || comm[4] == '\0')) {
                    kill(pid, SIGKILL);
                    klog("<6>t1e_postboot: restarted adbd pid=%d", pid);
                }
            }
        }
    }
    closedir(d);
}

int main(void) {
    klog("<6>t1e_postboot: started native second-stage helper");


    struct stat our_st;
    int have_adbd = (stat("/system/bin/adbd_t1e", &our_st) == 0);
    int bind_count = 0;
    int keys_seeded = 0;
    int usb_forced = 0;
    int boot_seen = 0;

    for (int tick = 0; tick < 1200; tick++) {
        usleep(tick < 200 ? 100000 : 250000);

        if (have_adbd) {
            struct stat apex_st;
            if (stat("/apex/com.android.adbd/bin/adbd", &apex_st) == 0) {
                if (apex_st.st_dev != our_st.st_dev || apex_st.st_ino != our_st.st_ino) {
                    if (mount("/system/bin/adbd_t1e", "/apex/com.android.adbd/bin/adbd", NULL, MS_BIND, NULL) == 0) {
                        bind_count++;
                        klog("<6>t1e_postboot: bind-mounted patched adbd (#%d)", bind_count);
                        kill_running_adbd();
                    }
                }
            }
        }

        if (!keys_seeded && access("/data/misc", F_OK) == 0 && access("/system/etc/adb_keys_t1e", R_OK) == 0) {
            mkdir("/data/misc/adb", 02750);
            chown("/data/misc/adb", 1000, 2000);
            chmod("/data/misc/adb", 02750);
            (void)setxattr("/data/misc/adb", "security.selinux", "u:object_r:adb_keys_file:s0", 28, 0);
            if (access("/data/misc/adb/adb_keys", F_OK) != 0) {
                if (copy_file("/system/etc/adb_keys_t1e", "/data/misc/adb/adb_keys", 0640, "u:object_r:adb_keys_file:s0") == 0) {
                    chown("/data/misc/adb/adb_keys", 1000, 2000);
                    klog("<6>t1e_postboot: seeded /data/misc/adb/adb_keys");
                }
            }
            keys_seeded = 1;
        }

        if (!usb_forced && bind_count > 0 && access("/data/property", F_OK) == 0) {
            usb_forced = 1; /* only attempt once to avoid reconnect loops */
            if (run_setprop("persist.adb.nonblocking_ffs", "false") ||
                run_setprop("sys.usb.ffs.aio_compat", "1") ||
                run_setprop("sys.usb.config", "adb")) {
                klog("<3>t1e_postboot: USB property request failed");
            } else {
                klog("<6>t1e_postboot: USB configuration requested");
            }
        }

        if (tick % 20 == 0) {
            char bc[16], usb[96], pvr[32];
            get_prop("sys.boot_completed", bc, sizeof(bc));
            get_prop("sys.usb.state", usb, sizeof(usb));
            get_prop("init.svc.pvrsrvctl", pvr, sizeof(pvr));
            klog("<6>t1e_postboot: boot_completed=%s usb_state=%s pvrsrvctl=%s",
                 bc, usb, pvr);
            boot_seen = strcmp(bc, "1") == 0;
            if (boot_seen && strstr(usb, "adb")) return 0;
        }
    }
    klog("<3>t1e_postboot: diagnostic timeout, boot_completed=%d", boot_seen);
    return 1;
}
