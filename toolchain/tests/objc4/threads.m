// SPDX-License-Identifier: Apache-2.0
// Locks and thread-local storage: @synchronized excludes other threads and may be entered
// again by the thread that holds it; +initialize runs once although many threads send a
// class its first message at once, and all of them wait for it; an atomic property hands
// out objects that stay valid while another thread replaces them; selectors and classes
// registered from many threads at once come out as one each; every thread has its own
// @synchronized and autorelease state.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <objc/objc-internal.h>
#include <objc/objc-sync.h>
#include <pthread.h>
#include <unistd.h>
#include "check.h"

enum { THREADS = 8 };

static atomic_int initialize_calls;
static atomic_int initialize_finished;
static atomic_int saw_unfinished;

@interface Slow : NSObject
+ (int)value;
@end
@implementation Slow
+ (void)initialize {
    if (self != [Slow class]) return;
    atomic_fetch_add(&initialize_calls, 1);
    usleep(50000);
    atomic_store(&initialize_finished, 1);
}
+ (int)value {
    if (!atomic_load(&initialize_finished)) atomic_fetch_add(&saw_unfinished, 1);
    return 31;
}
@end

static atomic_int payload_deallocs;
@interface Payload : NSObject {
@public
    long a, b;
}
@end
@implementation Payload
- (void)dealloc { a = b = -1; atomic_fetch_add(&payload_deallocs, 1); [super dealloc]; }
@end

@interface Box : NSObject
@property (atomic, retain) Payload *payload;
@end
@implementation Box
- (void)dealloc { [_payload release]; [super dealloc]; }
@end

static pthread_barrier_t barrier;
static id lock_object;
static long counter;          // guarded by @synchronized(lock_object)
static long recursion_depth;

static void *count_up(void *arg)
{
    pthread_barrier_wait(&barrier);
    for (int i = 0; i < 100000; i++) {
        @synchronized (lock_object) {
            long seen = counter;
            @synchronized (lock_object) {  // the holder may enter again
                counter = seen + 1;
            }
        }
    }
    return NULL;
}

static void *first_message(void *arg)
{
    pthread_barrier_wait(&barrier);
    return (void *)(long)[Slow value];
}

static atomic_int stop;
static void *writer(void *arg)
{
    Box *box = arg;
    long n = 0;
    while (!atomic_load(&stop)) {
        Payload *payload = [[Payload alloc] init];
        payload->a = n; payload->b = n * 2; n++;
        box.payload = payload;
        [payload release];
    }
    return (void *)n;
}
static void *property_reader(void *arg)
{
    Box *box = arg;
    long torn = 0;
    while (!atomic_load(&stop)) {
        void *pool = objc_autoreleasePoolPush();
        for (int i = 0; i < 100; i++) {
            Payload *payload = box.payload;  // retained and autoreleased under the lock
            torn += (payload->b != payload->a * 2);
        }
        objc_autoreleasePoolPop(pool);
    }
    return (void *)torn;
}

static SEL registered[THREADS][200];
static Class made[THREADS];
static void *registrar(void *arg)
{
    long index = (long)arg;
    pthread_barrier_wait(&barrier);
    for (int i = 0; i < 200; i++) {
        char name[32];
        snprintf(name, sizeof(name), "raceSelector%d:", i);
        registered[index][i] = sel_registerName(name);
    }
    Class cls = objc_allocateClassPair([NSObject class], "RacedClass", 0);
    if (cls) objc_registerClassPair(cls);
    made[index] = cls;
    return NULL;
}

static void *sync_errors(void *arg)
{
    // This thread does not hold the lock the main thread holds.
    return (void *)(long)objc_sync_exit(arg);
}

int main(void)
{
    pthread_t threads[THREADS];
    lock_object = [[NSObject alloc] init];

    // Mutual exclusion.
    pthread_barrier_init(&barrier, NULL, THREADS);
    for (int i = 0; i < THREADS; i++) pthread_create(&threads[i], NULL, count_up, NULL);
    for (int i = 0; i < THREADS; i++) pthread_join(threads[i], NULL);
    CHECK(counter == THREADS * 100000L);

    // The functions @synchronized compiles to.
    CHECK(objc_sync_enter(lock_object) == OBJC_SYNC_SUCCESS);
    CHECK(objc_sync_enter(lock_object) == OBJC_SYNC_SUCCESS);
    pthread_t other;
    void *result;
    pthread_create(&other, NULL, sync_errors, lock_object);
    pthread_join(other, &result);
    CHECK((long)result == OBJC_SYNC_NOT_OWNING_THREAD_ERROR);
    CHECK(objc_sync_exit(lock_object) == OBJC_SYNC_SUCCESS);
    CHECK(objc_sync_exit(lock_object) == OBJC_SYNC_SUCCESS);
    CHECK(objc_sync_exit(lock_object) == OBJC_SYNC_NOT_OWNING_THREAD_ERROR);
    CHECK(objc_sync_enter(nil) == OBJC_SYNC_SUCCESS && objc_sync_exit(nil) == OBJC_SYNC_SUCCESS);
    // Different objects are different locks: held together without waiting.
    id second = [[NSObject alloc] init];
    @synchronized (lock_object) { @synchronized (second) { recursion_depth = 2; } }
    CHECK(recursion_depth == 2);

    // +initialize once, and nobody gets past it early.
    pthread_barrier_destroy(&barrier);
    pthread_barrier_init(&barrier, NULL, THREADS);
    for (int i = 0; i < THREADS; i++) pthread_create(&threads[i], NULL, first_message, NULL);
    long sum = 0;
    for (int i = 0; i < THREADS; i++) { pthread_join(threads[i], &result); sum += (long)result; }
    CHECK(sum == THREADS * 31);
    CHECK(atomic_load(&initialize_calls) == 1);
    CHECK(atomic_load(&saw_unfinished) == 0);

    // An atomic property under replacement.
    Box *box = [[Box alloc] init];
    Payload *first = [[Payload alloc] init];
    box.payload = first;
    [first release];
    pthread_t writers[2], readers[4];
    for (int i = 0; i < 2; i++) pthread_create(&writers[i], NULL, writer, box);
    for (int i = 0; i < 4; i++) pthread_create(&readers[i], NULL, property_reader, box);
    usleep(300000);
    atomic_store(&stop, 1);
    long written = 0, torn = 0;
    for (int i = 0; i < 2; i++) { pthread_join(writers[i], &result); written += (long)result; }
    for (int i = 0; i < 4; i++) { pthread_join(readers[i], &result); torn += (long)result; }
    CHECK(written > 0);
    CHECK(torn == 0);
    [box release];
    CHECK(atomic_load(&payload_deallocs) == written + 1);

    // Registration from many threads at once.
    pthread_barrier_destroy(&barrier);
    pthread_barrier_init(&barrier, NULL, THREADS);
    for (long i = 0; i < THREADS; i++) pthread_create(&threads[i], NULL, registrar, (void *)i);
    for (int i = 0; i < THREADS; i++) pthread_join(threads[i], NULL);
    int same = 0, winners = 0;
    for (int t = 0; t < THREADS; t++) {
        for (int i = 0; i < 200; i++) same += (registered[t][i] == registered[0][i] && registered[t][i] != NULL);
        winners += (made[t] != Nil);
    }
    CHECK(same == THREADS * 200);
    CHECK(registered[0][0] != registered[0][1]);
    CHECK(winners == 1);  // one thread made the class; the others were told the name is taken
    CHECK(objc_lookUpClass("RacedClass") != Nil);

    [second release];
    [lock_object release];
    return done("threads");
}
