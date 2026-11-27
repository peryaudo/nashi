// SPDX-License-Identifier: Apache-2.0
// Autorelease pools (without ARC): a pool releases what was autoreleased in it, once per
// autorelease, newest first, when it is popped and not before; pools nest; a pool holds more
// objects than one of its pages; each thread has its own pools, and a thread that ends gives up
// what it autoreleased; the return-value hand-off keeps the count balanced.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/objc-internal.h>
#include <pthread.h>
#include "check.h"

static atomic_int deallocated;
static int order[16];
static int order_count;

@interface Item : NSObject {
@public
    int number;
}
@end
@implementation Item
- (void)dealloc {
    if (number > 0 && order_count < 16) order[order_count++] = number;
    atomic_fetch_add(&deallocated, 1);
    [super dealloc];
}
@end

static Item *make(int number) { Item *item = [[Item alloc] init]; item->number = number; return item; }

__attribute__((noinline)) static id returns_autoreleased(void) {
    return objc_autoreleaseReturnValue([[Item alloc] init]);
}
__attribute__((noinline)) static id returns_retained_autoreleased(Item *item) {
    return objc_retainAutoreleaseReturnValue(item);
}

static void *thread_with_pool(void *arg)
{
    void *pool = objc_autoreleasePoolPush();
    for (int i = 0; i < 1000; i++) [[[Item alloc] init] autorelease];
    int before = atomic_load(&deallocated);
    objc_autoreleasePoolPop(pool);
    return (void *)(long)(atomic_load(&deallocated) - before);
}

static void *thread_without_pool(void *arg)
{
    // No pool is pushed: the objects wait until the thread ends.
    for (int i = 0; i < 100; i++) [[[Item alloc] init] autorelease];
    return (void *)(long)atomic_load(&deallocated);
}

int main(void)
{
    // Released at the pop, not before; newest first.
    void *pool = objc_autoreleasePoolPush();
    Item *one = [make(1) autorelease];
    [make(2) autorelease];
    [make(3) autorelease];
    CHECK([one retainCount] == 1);
    CHECK(atomic_load(&deallocated) == 0);
    objc_autoreleasePoolPop(pool);
    CHECK(atomic_load(&deallocated) == 3);
    CHECK(order_count == 3 && order[0] == 3 && order[1] == 2 && order[2] == 1);

    // One release per autorelease.
    pool = objc_autoreleasePoolPush();
    Item *twice = make(0);
    [twice retain];
    [twice retain];
    [twice autorelease];
    [twice autorelease];
    CHECK([twice retainCount] == 3);
    objc_autoreleasePoolPop(pool);
    CHECK([twice retainCount] == 1);
    CHECK(atomic_load(&deallocated) == 3);
    [twice release];
    CHECK(atomic_load(&deallocated) == 4);

    // Nested pools: the inner pop leaves the outer pool's objects.
    order_count = 0;
    void *outer = objc_autoreleasePoolPush();
    [make(10) autorelease];
    void *inner = objc_autoreleasePoolPush();
    [make(11) autorelease];
    [make(12) autorelease];
    objc_autoreleasePoolPop(inner);
    CHECK(atomic_load(&deallocated) == 6);
    CHECK(order_count == 2 && order[0] == 12 && order[1] == 11);
    [make(13) autorelease];
    // Popping the outer pool pops what is inside it as well.
    objc_autoreleasePoolPush();
    [make(14) autorelease];
    objc_autoreleasePoolPop(outer);
    CHECK(atomic_load(&deallocated) == 9);
    CHECK(order_count == 5 && order[2] == 14 && order[3] == 13 && order[4] == 10);

    // @autoreleasepool, and more objects than a page holds.
    enum { MANY = 100000 };
    @autoreleasepool {
        for (int i = 0; i < MANY; i++) [[[Item alloc] init] autorelease];
        CHECK(atomic_load(&deallocated) == 9);
        @autoreleasepool {
            for (int i = 0; i < MANY; i++) [[[Item alloc] init] autorelease];
        }
        CHECK(atomic_load(&deallocated) == 9 + MANY);
    }
    CHECK(atomic_load(&deallocated) == 9 + 2 * MANY);
    int base = 9 + 2 * MANY;

    // The same object many times in one pool.
    @autoreleasepool {
        Item *repeated = make(0);
        for (int i = 0; i < 5000; i++) [[repeated retain] autorelease];
        CHECK([repeated retainCount] == 5001);
        [repeated autorelease];
    }
    CHECK(atomic_load(&deallocated) == base + 1);
    base += 1;

    // The return-value hand-off: whether or not the runtime skips the pool, the caller ends up
    // owning one reference and the object dies when it is released.
    @autoreleasepool {
        Item *handed = objc_retainAutoreleasedReturnValue(returns_autoreleased());
        CHECK([handed retainCount] >= 1);
        [handed release];
        Item *plain = returns_autoreleased();  // not claimed: the pool owns it
        CHECK([plain retainCount] == 1);
        Item *kept = make(0);
        Item *same = objc_retainAutoreleasedReturnValue(returns_retained_autoreleased(kept));
        CHECK(same == kept);
        [same release];
        [kept release];
    }
    CHECK(atomic_load(&deallocated) == base + 3);
    base += 3;

    // Another thread's pool is its own.
    @autoreleasepool {
        [[[Item alloc] init] autorelease];
        pthread_t thread;
        void *released = NULL;
        pthread_create(&thread, NULL, thread_with_pool, NULL);
        pthread_join(thread, &released);
        CHECK((long)released == 1000);
        CHECK(atomic_load(&deallocated) == base + 1000);  // this thread's object is still held
    }
    CHECK(atomic_load(&deallocated) == base + 1001);
    base += 1001;

    // A thread that never pushed a pool: its objects are released when it ends.
    pthread_t thread;
    void *seen = NULL;
    pthread_create(&thread, NULL, thread_without_pool, NULL);
    pthread_join(thread, &seen);
    CHECK((long)seen == base);  // none was released while the thread ran
    CHECK(atomic_load(&deallocated) == base + 100);

    return done("autorelease");
}
