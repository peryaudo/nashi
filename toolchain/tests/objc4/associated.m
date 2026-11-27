// SPDX-License-Identifier: Apache-2.0
// Associated objects (without ARC): a value is kept under a key of an object by the policy
// given (assigned, retained, copied), replaced and removed with the releases that policy owes,
// kept apart per object and per key, and released when the object is deallocated.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/objc-internal.h>
#include <pthread.h>
#include "check.h"

static atomic_int deallocated;
static atomic_int copies;

@interface Value : NSObject {
@public
    int number;
}
@end
@implementation Value
- (id)copyWithZone:(void *)zone {
    atomic_fetch_add(&copies, 1);
    Value *copy = [[Value alloc] init];
    copy->number = number + 1000;
    return copy;
}
- (void)dealloc { atomic_fetch_add(&deallocated, 1); [super dealloc]; }
@end

@interface Owner : NSObject
@end
@implementation Owner
@end

static char key1, key2, key3;

static void *worker(void *arg)
{
    long failures = 0;
    for (int i = 0; i < 2000; i++) {
        Owner *owner = [[Owner alloc] init];
        Value *value = [[Value alloc] init];
        value->number = i;
        objc_setAssociatedObject(owner, &key1, value, OBJC_ASSOCIATION_RETAIN);
        objc_setAssociatedObject(owner, &key2, value, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [value release];
        Value *read = objc_getAssociatedObject(owner, &key1);
        failures += (read != value || read->number != i);
        failures += (objc_getAssociatedObject(owner, &key2) != value);
        [owner release];
    }
    return (void *)failures;
}

int main(void)
{
    Owner *owner = [[Owner alloc] init];
    Owner *other = [[Owner alloc] init];
    Value *a = [[Value alloc] init], *b = [[Value alloc] init];
    a->number = 1; b->number = 2;

    CHECK(objc_getAssociatedObject(owner, &key1) == nil);

    // Retained: the association owns a reference.
    objc_setAssociatedObject(owner, &key1, a, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CHECK(objc_getAssociatedObject(owner, &key1) == a);
    CHECK([a retainCount] == 2);
    // Per key and per object.
    CHECK(objc_getAssociatedObject(owner, &key2) == nil);
    CHECK(objc_getAssociatedObject(other, &key1) == nil);
    objc_setAssociatedObject(other, &key1, b, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CHECK(objc_getAssociatedObject(owner, &key1) == a && objc_getAssociatedObject(other, &key1) == b);

    // Replaced: the old value is released, the new one retained.
    objc_setAssociatedObject(owner, &key1, b, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CHECK(objc_getAssociatedObject(owner, &key1) == b);
    CHECK([a retainCount] == 1 && [b retainCount] == 3);

    // Assigned: no reference is taken.
    objc_setAssociatedObject(owner, &key2, a, OBJC_ASSOCIATION_ASSIGN);
    CHECK(objc_getAssociatedObject(owner, &key2) == a);
    CHECK([a retainCount] == 1);

    // Copied: the association holds a copy.
    objc_setAssociatedObject(owner, &key3, a, OBJC_ASSOCIATION_COPY_NONATOMIC);
    Value *copy = objc_getAssociatedObject(owner, &key3);
    CHECK(copy != nil && copy != a && copy->number == 1001);
    CHECK(atomic_load(&copies) == 1);
    CHECK([a retainCount] == 1 && [copy retainCount] == 1);

    // An atomic association hands out a reference the pool owns.
    void *pool = objc_autoreleasePoolPush();
    objc_setAssociatedObject(other, &key2, b, OBJC_ASSOCIATION_RETAIN);
    CHECK([b retainCount] == 4);
    CHECK(objc_getAssociatedObject(other, &key2) == b);
    CHECK([b retainCount] == 5);
    objc_autoreleasePoolPop(pool);
    CHECK([b retainCount] == 4);
    objc_setAssociatedObject(other, &key2, nil, OBJC_ASSOCIATION_RETAIN);
    CHECK([b retainCount] == 3);

    // Set to nil: removed and released.
    objc_setAssociatedObject(owner, &key1, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CHECK(objc_getAssociatedObject(owner, &key1) == nil);
    CHECK([b retainCount] == 2);
    CHECK(atomic_load(&deallocated) == 0);

    // Removing all associations of one object leaves the other object's.
    objc_removeAssociatedObjects(owner);
    CHECK(objc_getAssociatedObject(owner, &key2) == nil && objc_getAssociatedObject(owner, &key3) == nil);
    CHECK(atomic_load(&deallocated) == 1);  // the copy
    CHECK(objc_getAssociatedObject(other, &key1) == b);

    // Deallocating the owner releases what it holds.
    objc_setAssociatedObject(owner, &key1, a, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(owner, &key3, a, OBJC_ASSOCIATION_COPY_NONATOMIC);
    CHECK([a retainCount] == 2 && atomic_load(&copies) == 2);
    [owner release];
    CHECK([a retainCount] == 1);
    CHECK(atomic_load(&deallocated) == 2);  // the second copy
    [other release];
    CHECK([b retainCount] == 1);

    // A class object can own associations.
    objc_setAssociatedObject([Owner class], &key1, a, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CHECK(objc_getAssociatedObject([Owner class], &key1) == a && [a retainCount] == 2);
    objc_setAssociatedObject([Owner class], &key1, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CHECK([a retainCount] == 1);

    // Many keys on one object.
    Owner *crowded = [[Owner alloc] init];
    static char keys[500];
    for (int i = 0; i < 500; i++) objc_setAssociatedObject(crowded, &keys[i], (i % 2) ? a : b, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    int right = 0;
    for (int i = 0; i < 500; i++) right += objc_getAssociatedObject(crowded, &keys[i]) == ((i % 2) ? a : b);
    CHECK(right == 500);
    CHECK([a retainCount] == 251 && [b retainCount] == 251);
    [crowded release];
    CHECK([a retainCount] == 1 && [b retainCount] == 1);

    [a release];
    [b release];
    CHECK(atomic_load(&deallocated) == 4);

    // Threads, each with its own objects. The atomic associations hand out references that
    // the threads give up when they end.
    pthread_t threads[4];
    long failures = 0;
    for (int i = 0; i < 4; i++) pthread_create(&threads[i], NULL, worker, NULL);
    for (int i = 0; i < 4; i++) { void *result; pthread_join(threads[i], &result); failures += (long)result; }
    CHECK(failures == 0);
    CHECK(atomic_load(&deallocated) == 4 + 4 * 2000);

    return done("associated");
}
