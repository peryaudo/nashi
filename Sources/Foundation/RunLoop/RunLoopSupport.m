// SPDX-License-Identifier: Apache-2.0
// The parts of the run loop that are written in Objective-C or C: the invocation class as a
// name, which thread a caller is on, and the method that prints a run loop.

#define _GNU_SOURCE
#import <Foundation/NSInvocation.h>
#import <Foundation/NSString.h>
#include <errno.h>
#include <poll.h>
#include <stdint.h>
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
// the callback that drains the main queue on the main thread (src/queue.c).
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
int _NashiRunLoopWaitForDispatch(int wakeFD, int64_t nanoseconds) {
    struct pollfd fds[] = {
        { .fd = wakeFD, .events = POLLIN },
        { .fd = _dispatch_get_main_queue_handle_4CF(), .events = POLLIN },
    };
    struct timespec timeout = {
        .tv_sec = nanoseconds / 1000000000,
        .tv_nsec = nanoseconds % 1000000000,
    };
    if (ppoll(fds, 2, &timeout, NULL) < 0) {
        if (errno == EINTR) return 0;
        abort();
    }
    if ((fds[0].revents | fds[1].revents) & (POLLERR | POLLHUP | POLLNVAL)) abort();
    // Acknowledge readiness before the callout so a new submission can wake the next pass.
    for (unsigned i = 0; i < 2; i++) {
        if (!(fds[i].revents & POLLIN)) continue;
        eventfd_t count;
        int result;
        do {
            result = eventfd_read(fds[i].fd, &count);
        } while (result < 0 && errno == EINTR);
        if (result < 0) abort();
    }
    return (fds[1].revents & POLLIN) != 0;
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
