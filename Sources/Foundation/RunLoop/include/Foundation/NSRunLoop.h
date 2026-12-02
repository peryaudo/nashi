// SPDX-License-Identifier: Apache-2.0
// What the run loop class needs of Objective-C's side (docs/spec/Foundation/RunLoop.md):
//
// - The type of a run loop mode, https://developer.apple.com/documentation/foundation/runloop/mode:
//   a string type that Swift sees as a structure around its raw value. The classes NSRunLoop,
//   NSTimer and NSPort themselves are written in Swift (RunLoop.swift, Timer.swift), where
//   `RunLoop.Mode` names this type.
// - The type that `getCFRunLoop()` returns,
//   https://developer.apple.com/documentation/corefoundation/cfrunloop. It is Core Foundation's;
//   it is declared here, as the reference alone and with no function, until that module exists.

#ifndef _FOUNDATION_NSRUNLOOP_H_
#define _FOUNDATION_NSRUNLOOP_H_

#include <Foundation/NSString.h>

typedef struct __attribute__((objc_bridge_mutable(id))) __CFRunLoop *CFRunLoopRef;

#if defined(__OBJC__)

typedef NSString *NSRunLoopMode __attribute__((swift_newtype(struct))) __attribute__((swift_private));

#endif

#endif
