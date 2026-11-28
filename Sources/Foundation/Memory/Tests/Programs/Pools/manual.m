// SPDX-License-Identifier: Apache-2.0
// NSAutoreleasePool, used as code without automatic reference counting uses it.

#import "Helpers.h"
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static long checks;
static long live;

static void checkAt(int holds, const char *what, int line) {
    checks += 1;
    if (!holds) {
        printf("FAILED (manual.m:%d): %s\n", line, what);
        fflush(stdout);
    }
}
#define CHECK(holds, what) checkAt((holds) ? 1 : 0, what, __LINE__)

@interface FMTracked : NSObject
@end

@implementation FMTracked
- (instancetype)init {
    self = [super init];
    if (self) live += 1;
    return self;
}
- (void)dealloc {
    live -= 1;
    [super dealloc];
}
@end

static void *otherThread(void *argument) {
    long *seen = argument;
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    [[[FMTracked alloc] init] autorelease];
    seen[0] = live;
    [pool drain];
    seen[1] = live;
    return NULL;
}

long FMPoolChecks(void) {
    long before = live;

    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    CHECK([pool isKindOfClass:[NSObject class]] && [pool retainCount] == 1, "a pool is an object with one reference");
    [[[FMTracked alloc] init] autorelease];
    [[[FMTracked alloc] init] autorelease];
    CHECK(live == before + 2, "autoreleased objects live while the pool does");
    [pool drain];
    CHECK(live == before, "drain releases every object of the pool");

    pool = [[NSAutoreleasePool alloc] init];
    [[[FMTracked alloc] init] autorelease];
    [pool release];
    CHECK(live == before, "release does what drain does");

    NSAutoreleasePool *outer = [[NSAutoreleasePool alloc] init];
    [[[FMTracked alloc] init] autorelease];
    NSAutoreleasePool *inner = [[NSAutoreleasePool alloc] init];
    [[[FMTracked alloc] init] autorelease];
    [[[FMTracked alloc] init] autorelease];
    CHECK(live == before + 3, "two pools, one inside the other");
    [inner drain];
    CHECK(live == before + 1, "the inner pool releases its own objects alone");
    [[[FMTracked alloc] init] autorelease];
    [outer drain];
    CHECK(live == before, "the outer pool takes what is autoreleased after the inner one is gone");

    pool = [[NSAutoreleasePool alloc] init];
    FMTracked *twice = [[FMTracked alloc] init];
    [twice retain];
    [twice retain];
    [NSAutoreleasePool addObject:twice];
    [NSAutoreleasePool addObject:twice];
    CHECK([twice retainCount] == 3, "+addObject: adds without a reference of its own");
    [pool drain];
    CHECK([twice retainCount] == 1 && live == before + 1, "an object added twice is released twice");
    pool = [[NSAutoreleasePool alloc] init];
    [pool addObject:twice];
    CHECK(live == before + 1, "-addObject: adds to the receiver");
    [pool drain];
    CHECK(live == before, "which releases it");

    pool = [[NSAutoreleasePool alloc] init];
    @autoreleasepool {
        [[[FMTracked alloc] init] autorelease];
        CHECK(live == before + 1, "an @autoreleasepool block inside a pool object");
    }
    CHECK(live == before, "is drained at its end");
    [[[FMTracked alloc] init] autorelease];
    [pool drain];
    @autoreleasepool {
        NSAutoreleasePool *inside = [[NSAutoreleasePool alloc] init];
        [[[FMTracked alloc] init] autorelease];
        [inside drain];
        CHECK(live == before, "a pool object inside an @autoreleasepool block");
    }

    // The receiver of -addObject: keeps the object, whatever pool of the runtime is on top.
    pool = [[NSAutoreleasePool alloc] init];
    FMTracked *kept = [[FMTracked alloc] init];
    @autoreleasepool {
        [pool addObject:kept];
        [[[FMTracked alloc] init] autorelease];
        CHECK(live == before + 2, "-addObject: on a pool object from inside an @autoreleasepool block");
    }
    CHECK(live == before + 1 && [kept retainCount] == 1, "adds to the receiver and not to the block");
    for (int i = 0; i < 100; i++) {
        @autoreleasepool {
            [pool addObject:[[FMTracked alloc] init]];
        }
    }
    CHECK(live == before + 101, "as many objects as are added");
    [pool drain];
    CHECK(live == before, "and the receiver releases them when it is drained");

    pool = [[NSAutoreleasePool alloc] init];
    [[[FMTracked alloc] init] autorelease];
    long seen[2] = { -1, -1 };
    pthread_t thread;
    CHECK(pthread_create(&thread, NULL, otherThread, seen) == 0 && pthread_join(thread, NULL) == 0, "a second thread");
    CHECK(seen[0] == before + 2 && seen[1] == before + 1 && live == before + 1, "has a stack of pools of its own");
    [pool drain];
    CHECK(live == before, "everything is released");
    return checks;
}

void FMReach(const char *what) {
    NSAutoreleasePool *outer = [[NSAutoreleasePool alloc] init];
    NSAutoreleasePool *inner = [[NSAutoreleasePool alloc] init];
    fflush(stdout);
    if (strcmp(what, "retain") == 0) {
        [inner retain];
    } else if (strcmp(what, "autorelease") == 0) {
        [inner autorelease];
    } else if (strcmp(what, "drain-outer") == 0) {
        [outer drain];
    } else if (strcmp(what, "add-outer") == 0) {
        [outer addObject:[[[NSObject alloc] init] retain]];
    } else {
        (void)inner;
    }
    printf("returned from %s\n", what);
    fflush(stdout);
    exit(0);
}
