// SPDX-License-Identifier: Apache-2.0
// A program with Objective-C and no Blocks runtime that loads a library of C (argv[1],
// blocks_late_lib.c) which brings one, for the whole process ("global", argv[2]) or for itself
// alone ("local"), and is handed blocks by it. No image registers after the Blocks runtime has
// come; the first thing done to a block (argv[3]) makes blocks objects all the same.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/objc-abi.h>
#include <objc/objc-internal.h>
#include <dlfcn.h>
#include "check.h"

typedef int (^IntBlock)(int);

int main(int argc, char **argv)
{
    if (argc != 4) return 2;
    int global_scope = strcmp(argv[2], "global") == 0;
    const char *first = argv[3];

    CHECK(dlsym(RTLD_DEFAULT, "_Block_copy") == NULL);
    void *handle = dlopen(argv[1], RTLD_NOW | (global_scope ? RTLD_GLOBAL : RTLD_LOCAL));
    if (!handle) {
        printf("dlopen failed: %s\n", dlerror());
        return 1;
    }
    CHECK((dlsym(RTLD_DEFAULT, "_Block_copy") != NULL) == global_scope);
    IntBlock (*late_global)(void) = (IntBlock (*)(void))dlsym(handle, "late_global");
    IntBlock (*late_heap)(int) = (IntBlock (*)(int))dlsym(handle, "late_heap");
    void (*late_retain)(IntBlock) = (void (*)(IntBlock))dlsym(handle, "late_retain");
    void *(*late_area)(int) = (void *(*)(int))dlsym(handle, "late_area");

    IntBlock heap = late_heap(40);
    IntBlock global = late_global();
    CHECK(heap(2) == 42);
    CHECK(global(2) == 3);

    // The first use; each leaves the block on the heap with two references.
    if (strcmp(first, "retainBlock") == 0) {
        CHECK(objc_retainBlock(heap) == heap);
    } else if (strcmp(first, "copy") == 0) {
        CHECK([heap copy] == heap);
    } else if (strcmp(first, "retain") == 0) {
        CHECK(objc_retain(heap) == heap);
    } else if (strcmp(first, "release") == 0) {
        late_retain(heap);
        late_retain(heap);
        objc_release(heap);
        CHECK(heap(1) == 41);
    } else if (strcmp(first, "global") == 0) {
        CHECK(objc_retainBlock(global) == global);
        late_retain(heap);
    } else {
        return 2;
    }

    Class base = objc_getClass("NSBlock");
    CHECK(object_getClass(heap) == (Class)late_area(1));
    // Foundation/BlockClasses N3. First use must register the copied block by name.
    CHECK(objc_getClass("__NSMallocBlock__") == object_getClass(heap));
    CHECK(object_getClass(global) == (Class)late_area(2));
    CHECK(class_getSuperclass((Class)late_area(0)) == base);
    CHECK(class_getSuperclass((Class)late_area(1)) == base);
    CHECK(class_getSuperclass((Class)late_area(2)) == base);
    CHECK([heap isKindOfClass:base]);
    CHECK([global copy] == global);
    CHECK(objc_retain(global) == global);
    CHECK([heap retain] == heap);
    objc_release(heap);
    CHECK(objc_retainBlock(heap) == heap);
    [heap release];

    // The count is the Blocks runtime's: two references are left, and the second release frees.
    id weak = nil;
    CHECK(objc_initWeak(&weak, heap) == heap);
    [heap release];
    id loaded = objc_loadWeakRetained(&weak);
    CHECK(loaded == heap);
    [loaded release];
    CHECK(heap(1) == 41);
    objc_release(heap);
    CHECK(objc_loadWeakRetained(&weak) == nil);
    objc_destroyWeak(&weak);
    return done("blocks_late");
}
