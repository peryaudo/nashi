// SPDX-License-Identifier: Apache-2.0
// NSAutoreleasePool over the autorelease pools of the Objective-C runtime library
// (https://developer.apple.com/documentation/foundation/nsautoreleasepool). A pool object
// holds one pool of the runtime, opened when the object is initialized and closed when it
// is deallocated. Each thread keeps its pool objects as a stack, the innermost first.
//
// The documentation says what draining the innermost pool does and that an object is added
// to the top pool. Adding to or draining a pool that is not the innermost one of its
// thread, and retaining or autoreleasing a pool (which need NSException), are unimplemented.

#import <Foundation/NSAutoreleasePool.h>
#import "../Root/NashiUnimplemented.h"

// The entry points the compiler itself emits for @autoreleasepool and for autorelease.
extern void * _Nullable objc_autoreleasePoolPush(void);
extern void objc_autoreleasePoolPop(void * _Nullable pool);
extern id _Nullable objc_autorelease(id _Nullable object);

static __thread NSAutoreleasePool *innermost;

@implementation NSAutoreleasePool {
    void *_runtimePool;
    NSAutoreleasePool *_outer;
    BOOL _opened;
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
    objc_autorelease(anObject);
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
        innermost = _outer;
        objc_autoreleasePoolPop(_runtimePool);
    }
    [super dealloc];
}

@end
