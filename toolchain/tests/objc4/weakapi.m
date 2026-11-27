// SPDX-License-Identifier: Apache-2.0
// The weak-reference functions compiled code calls (without ARC, so that the test makes each
// call itself): init, load, store, copy, move and destroy keep the table of weak references
// right, and a registered reference is cleared when the object is deallocated.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/objc-internal.h>
#include "check.h"

static int deallocated;
static id *observed_slot;
static int observed_nil_in_dealloc;

@interface Target : NSObject
@end
@implementation Target
- (void)dealloc {
    // While the object deallocates, a weak reference to it loads as nil.
    if (observed_slot) observed_nil_in_dealloc = (objc_loadWeakRetained(observed_slot) == nil);
    deallocated++;
    [super dealloc];
}
@end

int main(void)
{
    Target *t = [[Target alloc] init];
    id slot1 = nil, slot2 = nil, slot3 = nil, slot4 = nil;

    CHECK(objc_initWeak(&slot1, t) == t);
    CHECK(slot1 == t);
    CHECK([t retainCount] == 1);  // a weak reference does not retain

    id loaded = objc_loadWeakRetained(&slot1);
    CHECK(loaded == t && [t retainCount] == 2);
    [loaded release];

    void *pool = objc_autoreleasePoolPush();
    CHECK(objc_loadWeak(&slot1) == t);  // retained and autoreleased
    CHECK([t retainCount] == 2);
    objc_autoreleasePoolPop(pool);
    CHECK([t retainCount] == 1);

    objc_copyWeak(&slot2, &slot1);
    CHECK(slot2 == t && slot1 == t);
    objc_moveWeak(&slot3, &slot2);
    CHECK(slot3 == t && slot2 == nil);

    CHECK(objc_storeWeak(&slot1, nil) == nil);
    CHECK(slot1 == nil && objc_loadWeakRetained(&slot1) == nil);
    CHECK(objc_storeWeak(&slot1, t) == t);

    // A reference that was destroyed is not written at deallocation.
    objc_initWeak(&slot4, t);
    objc_destroyWeak(&slot4);
    slot4 = (id)0x1234;

    // Replacing a reference to one object with a reference to another.
    Target *other = [[Target alloc] init];
    CHECK(objc_storeWeak(&slot3, other) == other);
    CHECK(slot3 == other);

    observed_slot = &slot1;
    [t release];
    CHECK(deallocated == 1);
    CHECK(observed_nil_in_dealloc == 1);
    CHECK(slot1 == nil);             // cleared
    CHECK(slot3 == other);           // points elsewhere: untouched
    CHECK(slot4 == (id)0x1234);      // unregistered: untouched
    CHECK(objc_loadWeakRetained(&slot1) == nil);

    observed_slot = NULL;
    [other release];
    CHECK(deallocated == 2);
    CHECK(slot3 == nil);

    // A reference to nil from the start.
    id empty = (id)0x5678;
    CHECK(objc_initWeak(&empty, nil) == nil);
    CHECK(empty == nil && objc_loadWeakRetained(&empty) == nil);
    objc_destroyWeak(&empty);

    return done("weakapi");
}
