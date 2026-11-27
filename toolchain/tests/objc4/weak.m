// SPDX-License-Identifier: Apache-2.0
// Weak references (compiled with ARC): a weak variable reads the object while it lives and nil
// from the moment its deallocation starts; every weak reference to an object is cleared, however
// many there are; threads that load weak references while other threads release the objects see
// the object or nil. (The runtime's weak functions are called directly in weakapi.m.)

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <pthread.h>
#include "check.h"

static atomic_int deallocated;
static __weak id seen_in_dealloc;
static int weak_was_nil_in_dealloc;
static __weak id global_weak;

@interface Target : NSObject
@property (nonatomic, weak) id partner;
@property (nonatomic, assign) int number;
@end
@implementation Target
- (void)dealloc {
    // A weak reference to an object that is being deallocated reads nil.
    weak_was_nil_in_dealloc = (global_weak == nil);
    atomic_fetch_add(&deallocated, 1);
}
@end

enum { SHARED = 64, ROUNDS = 2000, READERS = 4 };
static __weak id shared[SHARED];
static atomic_int stop;
static atomic_long read_alive, read_nil, read_wrong;

static void *reader(void *arg)
{
    while (!atomic_load(&stop)) {
        for (int i = 0; i < SHARED; i++) {
            @autoreleasepool {
                Target *t = shared[i];
                if (!t) atomic_fetch_add(&read_nil, 1);
                else if (t.number == i) atomic_fetch_add(&read_alive, 1);
                else atomic_fetch_add(&read_wrong, 1);
            }
        }
    }
    return NULL;
}

int main(void)
{
    // A weak variable follows the life of the object.
    __weak Target *weak;
    @autoreleasepool {
        Target *strong = [[Target alloc] init];
        weak = strong;
        global_weak = strong;
        CHECK(weak == strong && weak != nil);
        CHECK(atomic_load(&deallocated) == 0);
        Target *again = weak;  // reading retains: the object stays for this scope
        CHECK(again == strong);
    }
    CHECK(atomic_load(&deallocated) == 1);
    CHECK(weak == nil);
    CHECK(global_weak == nil);
    CHECK(weak_was_nil_in_dealloc == 1);

    // A weak property, and a cycle that weak breaks.
    @autoreleasepool {
        Target *a = [[Target alloc] init];
        @autoreleasepool {
            Target *b = [[Target alloc] init];
            a.partner = b;
            b.partner = a;
            CHECK(a.partner == b && b.partner == a);
        }
        CHECK(atomic_load(&deallocated) == 2);  // b is gone
        CHECK(a.partner == nil);
    }
    CHECK(atomic_load(&deallocated) == 3);

    // Many weak references to one object: all are cleared.
    enum { MANY = 5000 };
    static __weak id many[MANY];
    @autoreleasepool {
        Target *t = [[Target alloc] init];
        for (int i = 0; i < MANY; i++) many[i] = t;
        int alive = 0;
        for (int i = 0; i < MANY; i++) alive += (many[i] == t);
        CHECK(alive == MANY);
        // Some go away before the object does.
        for (int i = 0; i < MANY; i += 2) many[i] = nil;
    }
    CHECK(atomic_load(&deallocated) == 4);
    int cleared = 0;
    for (int i = 0; i < MANY; i++) cleared += (many[i] == nil);
    CHECK(cleared == MANY);

    // Weak references to many objects, each cleared with its own.
    @autoreleasepool {
        Target *objects[200];
        for (int i = 0; i < 200; i++) { objects[i] = [[Target alloc] init]; many[i] = objects[i]; }
        for (int i = 0; i < 200; i += 2) objects[i] = nil;
        int right = 0;
        for (int i = 0; i < 200; i++) right += (i % 2 == 0) ? (many[i] == nil) : (many[i] == objects[i]);
        CHECK(right == 200);
    }
    CHECK(atomic_load(&deallocated) == 204);

    // Readers against releases.
    pthread_t threads[READERS];
    for (int i = 0; i < READERS; i++) pthread_create(&threads[i], NULL, reader, NULL);
    for (int round = 0; round < ROUNDS; round++) {
        @autoreleasepool {
            Target *objects[SHARED];
            for (int i = 0; i < SHARED; i++) {
                objects[i] = [[Target alloc] init];
                objects[i].number = i;
                shared[i] = objects[i];
            }
            for (int i = 0; i < SHARED; i++) objects[i] = nil;
        }
    }
    atomic_store(&stop, 1);
    for (int i = 0; i < READERS; i++) pthread_join(threads[i], NULL);
    CHECK(atomic_load(&read_wrong) == 0);
    CHECK(atomic_load(&read_alive) + atomic_load(&read_nil) > 0);
    CHECK(atomic_load(&deallocated) == 204 + ROUNDS * SHARED);
    int left = 0;
    for (int i = 0; i < SHARED; i++) left += (shared[i] != nil);
    CHECK(left == 0);

    return done("weak");
}
