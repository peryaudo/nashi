// SPDX-License-Identifier: Apache-2.0
// The parts of the run loop that are written in Objective-C or C: the invocation class as a
// name, which thread a caller is on, and the method that prints a run loop.

#import <Foundation/NSInvocation.h>
#import <Foundation/NSString.h>
#include <errno.h>
#include <stdlib.h>
#include <sys/eventfd.h>
#include <sys/syscall.h>
#include <unistd.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

// Whether the caller is on the thread the process started with: on Linux the one thread whose
// id is the id of the process (gettid(2)).
__attribute__((visibility("hidden")))
int _NashiRunLoopOnMainThread(void) {
    return syscall(SYS_gettid) == getpid();
}

// The Linux toolchain's libdispatch exposes its run-loop notification fd and
// the callback that drains the main queue on the main thread (swiftlang/swift-corelibs-libdispatch, src/queue.c).
extern int _dispatch_get_main_queue_handle_4CF(void);
extern void _dispatch_main_queue_callback_4CF(void *);

__attribute__((visibility("hidden")))
int _NashiRunLoopMakeWakeFD(void) {
    int fd = eventfd(0, EFD_CLOEXEC | EFD_NONBLOCK);
    if (fd < 0) abort();
    return fd;
}

__attribute__((visibility("hidden")))
void _NashiRunLoopSignalWakeFD(int fd) {
    int result;
    do {
        result = eventfd_write(fd, 1);
    } while (result < 0 && errno == EINTR);
    if (result < 0 && errno != EAGAIN) abort();
}

__attribute__((visibility("hidden")))
int _NashiRunLoopDispatchFD(void) {
    return _dispatch_get_main_queue_handle_4CF();
}

__attribute__((visibility("hidden")))
void _NashiRunLoopAcknowledgeFD(int fd) {
    eventfd_t count;
    int result;
    do {
        result = eventfd_read(fd, &count);
    } while (result < 0 && errno == EINTR);
    if (result < 0) abort();
}

__attribute__((visibility("hidden")))
void _NashiRunLoopDrainDispatch(void) {
    _dispatch_main_queue_callback_4CF(NULL);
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
