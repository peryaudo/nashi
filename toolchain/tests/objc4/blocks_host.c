// SPDX-License-Identifier: Apache-2.0
// A program without blocks and without a Blocks runtime that loads the libraries named on its
// command line, each for itself alone (RTLD_LOCAL), and calls `plugin_run` in those that have
// it. The Blocks runtime arrives with the library that needs it.

#include <dlfcn.h>
#include <stdio.h>

int main(int argc, char **argv)
{
    for (int i = 1; i < argc; i++) {
        void *handle = dlopen(argv[i], RTLD_NOW | RTLD_LOCAL);
        if (!handle) {
            printf("dlopen failed: %s\n", dlerror());
            return 1;
        }
        int (*run)(void) = (int (*)(void))dlsym(handle, "plugin_run");
        printf("loaded %d%s\n", i, run ? "" : " (nothing to run)");
        fflush(stdout);
        if (run && run() != 0) return 1;
        fflush(stdout);
    }
    return 0;
}
