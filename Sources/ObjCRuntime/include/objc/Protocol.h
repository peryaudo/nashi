// SPDX-License-Identifier: Apache-2.0
// The class of protocol objects, declared from
// https://developer.apple.com/documentation/objectivec/protocol. The class is the runtime
// library's own; it has no documented member.

#ifndef NASHI_OBJC_PROTOCOL_H
#define NASHI_OBJC_PROTOCOL_H

#if defined(__OBJC__)

#include <objc/NSObject.h>

@interface Protocol : NSObject
@end

#endif

#endif
