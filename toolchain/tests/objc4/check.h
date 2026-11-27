// SPDX-License-Identifier: Apache-2.0
// Helpers of the tests of the Objective-C runtime (toolchain/tests/test_objc4.py).
// A test counts its checks and ends with the line `done <name>: <n> checks`; the
// runner knows the number, so a check that was not reached fails the test.

#ifndef NASHI_OBJC4_CHECK_H
#define NASHI_OBJC4_CHECK_H

#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static atomic_int checks_made;
static atomic_int checks_failed;

#define CHECK(condition)                                                    \
    do {                                                                    \
        atomic_fetch_add(&checks_made, 1);                                  \
        if (!(condition)) {                                                 \
            atomic_fetch_add(&checks_failed, 1);                            \
            fprintf(stderr, "%s:%d: check failed: %s\n", __FILE__,          \
                    __LINE__, #condition);                                  \
        }                                                                   \
    } while (0)

#define CHECK_STR(actual, expected)                                         \
    do {                                                                    \
        const char *actual_ = (actual);                                     \
        atomic_fetch_add(&checks_made, 1);                                  \
        if (!actual_ || strcmp(actual_, (expected)) != 0) {                 \
            atomic_fetch_add(&checks_failed, 1);                            \
            fprintf(stderr, "%s:%d: check failed: %s is \"%s\", not \"%s\"\n", \
                    __FILE__, __LINE__, #actual, actual_ ? actual_ : "(null)", \
                    (expected));                                            \
        }                                                                   \
    } while (0)

// Ends the test: status 1 if a check failed.
static inline int done(const char *name)
{
    fflush(stderr);
    if (atomic_load(&checks_failed) != 0) {
        printf("FAILED %s: %d of %d checks\n", name, atomic_load(&checks_failed), atomic_load(&checks_made));
        return 1;
    }
    printf("done %s: %d checks\n", name, atomic_load(&checks_made));
    return 0;
}

#endif
