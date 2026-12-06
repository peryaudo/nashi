// SPDX-License-Identifier: Apache-2.0
// The parts of the threading classes written in Objective-C or C
// (docs/spec/Foundation/Threading.md): the methods that print a lock, a thread and a queue,
// the frames of the calling thread's stack, and the array `executionBlocks` returns. The
// classes are written in Swift (Sources/Foundation/Threading). Swift's own `description` of the
// root class sends the Objective-C message and cannot be overridden from Swift, so the methods
// are added here and their text is made in Swift.

#import <Foundation/NSArray.h>
#import <Foundation/NSString.h>
#include <execinfo.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

extern NSString *_NashiThreadingDescription(id object);
extern void _NashiThreadingExecutionBlockRead(void) __attribute__((noreturn));

@interface NSLock : NSObject
@end
@interface NSRecursiveLock : NSObject
@end
@interface NSCondition : NSObject
@end
@interface NSThread : NSObject
@end
@interface NSOperationQueue : NSObject
@end

#define NASHI_DESCRIBED(class)                                                                     \
    @implementation class (NashiDescription)                                                       \
    -(NSString *)description {                                                                     \
        return _NashiThreadingDescription(self);                                                   \
    }                                                                                              \
    -(NSString *)debugDescription {                                                                \
        return _NashiThreadingDescription(self);                                                   \
    }                                                                                              \
    @end

NASHI_DESCRIBED(NSLock)
NASHI_DESCRIBED(NSRecursiveLock)
NASHI_DESCRIBED(NSCondition)
NASHI_DESCRIBED(NSThread)
NASHI_DESCRIBED(NSOperationQueue)

// The return addresses of the caller's stack, innermost first, without this function's frame.
__attribute__((visibility("hidden"), noinline))
int _NashiThreadingCallStack(void **buffer, int size) {
    void *frames[size + 1];
    int count = backtrace(frames, size + 1);
    if (count <= 1) {
        return 0;
    }
    for (int index = 1; index < count; index++) {
        buffer[index - 1] = frames[index];
    }
    return count - 1;
}

__attribute__((visibility("hidden")))
char **_NashiThreadingSymbols(void *const *buffer, int count) {
    return backtrace_symbols(buffer, count);
}

// An array of `count` elements, none of which can be read (BlockOperation.executionBlocks),
// returned retained, as Swift takes the result of a function it declares.
@interface _NashiExecutionBlocks : NSArray {
  @package
    NSUInteger _count;
}
@end

@implementation _NashiExecutionBlocks

- (NSUInteger)count {
    return _count;
}

- (id)objectAtIndex:(NSUInteger)index {
    _NashiThreadingExecutionBlockRead();
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

@end

__attribute__((visibility("hidden")))
id _NashiThreadingExecutionBlocks(NSInteger count) {
    _NashiExecutionBlocks *array = [[_NashiExecutionBlocks alloc] init];
    array->_count = (NSUInteger)count;
    return array;
}
