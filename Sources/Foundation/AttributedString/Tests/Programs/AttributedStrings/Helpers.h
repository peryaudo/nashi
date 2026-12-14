// SPDX-License-Identifier: Apache-2.0
#include <errno.h>
#include <signal.h>
#include <stdbool.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>

static inline bool rangeConversionTraps(void (*convert)(void)) {
    pid_t child = fork();
    if (child < 0) return false;
    if (child == 0) {
        const struct rlimit limit = {0, 0};
        if (setrlimit(RLIMIT_CORE, &limit) != 0) _exit(1);
        convert();
        _exit(0);
    }

    int status;
    pid_t waited;
    do {
        waited = waitpid(child, &status, 0);
    } while (waited < 0 && errno == EINTR);
    return waited == child && WIFSIGNALED(status)
        && (WTERMSIG(status) == SIGILL || WTERMSIG(status) == SIGTRAP);
}
