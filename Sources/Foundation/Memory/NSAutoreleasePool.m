// SPDX-License-Identifier: Apache-2.0
// NSAutoreleasePool over the autorelease pools of the Objective-C runtime library
// (https://developer.apple.com/documentation/foundation/nsautoreleasepool). A pool object
// holds one pool of the runtime, opened when the object is initialized and closed when it
// is deallocated. Each thread keeps its pool objects as a stack, the innermost first.
//
// -addObject: keeps the object in a list of the receiver, which the receiver releases, last
// added first, before it closes its pool of the runtime: the runtime's top pool may be one a
// block opened inside the receiver (@autoreleasepool, autoreleasepool(invoking:)), which
// ends before the receiver does. The documentation does not say in which order a pool
// releases what was added to it and what was autoreleased into it.
//
// Adding to or draining a pool object that is not the innermost one of its thread, and
// retaining or autoreleasing a pool (which need NSException), are unimplemented.

#import <Foundation/NSAutoreleasePool.h>
#import "../Root/NashiUnimplemented.h"
#include <stdlib.h>

// The entry points the compiler itself emits for @autoreleasepool and for autorelease.
extern void * _Nullable objc_autoreleasePoolPush(void);
extern void objc_autoreleasePoolPop(void * _Nullable pool);
extern id _Nullable objc_autorelease(id _Nullable object);

static __thread NSAutoreleasePool *innermost;

@implementation NSAutoreleasePool {
    void *_runtimePool;
    NSAutoreleasePool *_outer;
    BOOL _opened;
    id *_added;
    size_t _addedCount;
    size_t _addedCapacity;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _outer = innermost;
        innermost = self;
        _runtimePool = objc_autoreleasePoolPush();
        _opened = YES;
    }
    return self;
}

+ (void)addObject:(id)anObject {
    objc_autorelease(anObject);
}

- (void)addObject:(id)anObject {
    if (innermost != self) {
        NASHI_UNIMPLEMENTED("NSAutoreleasePool.addObject:");
    }
    if (_addedCount == _addedCapacity) {
        size_t capacity = _addedCapacity ? 2 * _addedCapacity : 8;
        id *grown = realloc(_added, capacity * sizeof(id));
        if (grown == NULL) {
            abort();
        }
        _added = grown;
        _addedCapacity = capacity;
    }
    _added[_addedCount++] = anObject;
}

- (void)drain {
    [self release];
}

- (instancetype)retain {
    NASHI_UNIMPLEMENTED("NSAutoreleasePool.retain");
}

- (instancetype)autorelease {
    NASHI_UNIMPLEMENTED("NSAutoreleasePool.autorelease");
}

- (void)dealloc {
    if (_opened) {
        if (innermost != self) {
            NASHI_UNIMPLEMENTED("NSAutoreleasePool.drain");
        }
        // An object that is released here may add another to the receiver.
        while (_addedCount > 0) {
            [_added[--_addedCount] release];
        }
        free(_added);
        _added = NULL;
        _addedCapacity = 0;
        innermost = _outer;
        objc_autoreleasePoolPop(_runtimePool);
    }
    [super dealloc];
}

@end
