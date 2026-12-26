#define _GNU_SOURCE
#include <errno.h>
#include <grp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

/*
 * Minimal static x86 su for Casper VIA T1E / Ramos i9 (Android 4.2.2, Linux 3.4.34).
 * Restricted to uid 0 (root) and uid 2000 (adb shell) so untrusted apps cannot use it.
 */
int main(int argc, char *argv[]) {
    if (argc == 2 && strcmp(argv[1], "--version") == 0) {
        puts("t1e-su 1.0 (uid=0/2000)");
        return 0;
    }

    uid_t ruid = getuid();
    if (ruid != 0 && ruid != 2000) {
        fprintf(stderr, "su: permission denied (uid=%u)\n", (unsigned)ruid);
        return 1;
    }

    gid_t root_gid = 0;
    if (setgroups(1, &root_gid) != 0) {
        perror("su: setgroups");
        return 1;
    }
    if (setresgid(0, 0, 0) != 0) {
        perror("su: setresgid");
        return 1;
    }
    if (setresuid(0, 0, 0) != 0) {
        perror("su: setresuid");
        return 1;
    }

    int idx = 1;
    /* Optional target user "0" or "root" */
    if (idx < argc && (strcmp(argv[idx], "0") == 0 || strcmp(argv[idx], "root") == 0)) {
        idx++;
    }

    const char *sh = "/system/bin/sh";
    if (idx >= argc) {
        char *args[] = { (char *)sh, NULL };
        execv(sh, args);
        perror("su: execv /system/bin/sh");
        return 127;
    }

    if (strcmp(argv[idx], "-c") == 0) {
        int rem = argc - idx;
        char **args = calloc((size_t)(rem + 2), sizeof(char *));
        if (!args) return 1;
        args[0] = (char *)sh;
        for (int i = 0; i < rem; i++) {
            args[i + 1] = argv[idx + i];
        }
        args[rem + 1] = NULL;
        execv(sh, args);
        perror("su: execv /system/bin/sh -c");
        return 127;
    }

    execvp(argv[idx], &argv[idx]);
    perror("su: execvp");
    return 127;
}
