// SPDX-License-Identifier: Apache-2.0
// The parts of the run loop that are written in Objective-C or C: the invocation class as a
// name, which thread a caller is on, and the method that prints a run loop.

#import <Foundation/NSInvocation.h>
#import <Foundation/NSString.h>
#include <sys/syscall.h>
#include <unistd.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

// Whether the caller is on the thread the process started with: on Linux the one thread whose
// id is the id of the process (gettid(2)).
__attribute__((visibility("hidden")))
int _NashiRunLoopOnMainThread(void) {
    return syscall(SYS_gettid) == getpid();
}

@implementation NSInvocation
@end

// The class is written in Swift (RunLoop.swift). Swift's own `description` of the root class
// sends the Objective-C message and cannot be overridden from Swift, so the method is added here
// and its text is made in Swift.
@interface NSRunLoop : NSObject
@end

extern NSString *_NashiRunLoopDescription(NSRunLoop *loop);

@implementation NSRunLoop (NashiDescription)

- (NSString *)description {
    return _NashiRunLoopDescription(self);
}

@end
