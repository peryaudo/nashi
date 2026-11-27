// SPDX-License-Identifier: Apache-2.0
// Reference counting (without ARC): the count kept beside the class pointer overflows into the
// side table and comes back; threads that retain and release one object leave its count as it
// was; an object is deallocated exactly once, when its last reference goes; a class that
// implements retain and release itself is called by the functions compiled code uses.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/objc-internal.h>
#include <pthread.h>
#include "check.h"

static atomic_int deallocated;

@interface Counted : NSObject
@end
@implementation Counted
- (void)dealloc { atomic_fetch_add(&deallocated, 1); [super dealloc]; }
@end

static int custom_retains, custom_releases;
@interface Custom : NSObject
@end
@implementation Custom
- (id)retain { custom_retains++; return [super retain]; }
- (oneway void)release { custom_releases++; [super release]; }
@end

enum { THREADS = 8, ROUNDS = 200000 };
static void *hammer(void *arg)
{
    id object = arg;
    for (int i = 0; i < ROUNDS; i++) { objc_retain(object); objc_retain(object); objc_release(object); }
    for (int i = 0; i < ROUNDS; i++) objc_release(object);
    return NULL;
}

int main(void)
{
    Counted *object = [[Counted alloc] init];
    CHECK([object retainCount] == 1);
    CHECK(_objc_rootRetainCount(object) == 1);

    // Far past what the inline count holds.
    enum { MANY = 1000000 };
    for (int i = 0; i < MANY; i++) [object retain];
    CHECK([object retainCount] == MANY + 1);
    for (int i = 0; i < MANY / 2; i++) objc_release(object);
    CHECK([object retainCount] == MANY / 2 + 1);
    for (int i = 0; i < MANY / 2; i++) [object release];
    CHECK([object retainCount] == 1);
    CHECK(atomic_load(&deallocated) == 0);

    // Around the boundary, one step at a time.
    int wrong = 0;
    for (int i = 1; i <= 600; i++) { [object retain]; wrong += ([object retainCount] != (unsigned)i + 1); }
    for (int i = 600; i >= 1; i--) { [object release]; wrong += ([object retainCount] != (unsigned)i); }
    CHECK(wrong == 0);

    // Threads.
    pthread_t threads[THREADS];
    for (int i = 0; i < THREADS; i++) pthread_create(&threads[i], NULL, hammer, object);
    for (int i = 0; i < THREADS; i++) pthread_join(threads[i], NULL);
    CHECK([object retainCount] == 1);
    CHECK(atomic_load(&deallocated) == 0);
    [object release];
    CHECK(atomic_load(&deallocated) == 1);

    // Each object once.
    for (int i = 0; i < 10000; i++) {
        Counted *each = [[Counted alloc] init];
        [each retain];
        [each release];
        [each release];
    }
    CHECK(atomic_load(&deallocated) == 10001);

    // objc_retain and objc_release call a class's own retain and release.
    Custom *custom = [[Custom alloc] init];
    CHECK(objc_retain(custom) == custom);
    CHECK(custom_retains == 1 && [custom retainCount] == 2);
    objc_release(custom);
    CHECK(custom_releases == 1 && [custom retainCount] == 1);
    objc_release(custom);
    CHECK(custom_releases == 2);

    // nil is retained and released as nothing.
    CHECK(objc_retain(nil) == nil);
    objc_release(nil);
    CHECK(objc_autorelease(nil) == nil);

    // +alloc and +new give a zeroed object with one reference, of the class asked for.
    Counted *fresh = [Counted new];
    CHECK(object_getClass(fresh) == [Counted class] && [fresh retainCount] == 1);
    [fresh release];
    id raw = class_createInstance([Counted class], 32);
    CHECK(object_getClass(raw) == [Counted class]);
    char *extra = object_getIndexedIvars(raw);
    int zero = 1;
    for (int i = 0; i < 32; i++) zero &= (extra[i] == 0);
    CHECK(zero);
    object_dispose(raw);
    CHECK(atomic_load(&deallocated) == 10002);  // only `fresh`: object_dispose does not send -dealloc

    return done("refcount");
}
