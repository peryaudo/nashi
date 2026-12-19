// SPDX-License-Identifier: Apache-2.0
// Observe successful weak loads of the live witness after the runtime releases its side-table
// lock. The ELF interposer forwards every load to the real runtime function.

#define _GNU_SOURCE
#import "Helpers.h"
#include <dlfcn.h>
#include <pthread.h>
#include <stdlib.h>

static _Thread_local void (*weakLoadHook)(void);
static _Thread_local id weakLoadWitness;

void NTWatchWeakLoads(id witness, void (*hook)(void)) {
    weakLoadWitness = witness;
    weakLoadHook = hook;
}

static id (*loadWeakRetained)(id *);
static pthread_once_t resolveOnce = PTHREAD_ONCE_INIT;

static void resolveLoad(void) {
    loadWeakRetained = (id (*)(id *))dlsym(RTLD_NEXT, "objc_loadWeakRetained");
    if (!loadWeakRetained) {
        abort();
    }
}

id objc_loadWeakRetained(id *location) {
    pthread_once(&resolveOnce, resolveLoad);
    id loaded = loadWeakRetained(location);
    if (loaded && loaded == weakLoadWitness && weakLoadHook) {
        weakLoadHook();
    }
    return loaded;
}
