// SPDX-License-Identifier: Apache-2.0
// The head of the URL components class, declared from
// https://developer.apple.com/documentation/foundation/nsurlcomponents and
// https://developer.apple.com/documentation/foundation/nscopying/copy(with:)
// (docs/spec/Foundation/URLComponents.md, "On the target"). As in Apple's framework, the head is
// a class of Objective-C and the objects it makes are of its Swift subclass
// `_NSSwiftURLComponents` (swift-foundation, Sources/FoundationEssentials/URL/URLComponents_ObjC.swift),
// which holds the value (Sources/Foundation/URLComponents/URLComponents.swift). The rest of the
// members are Swift's (NSURLComponentsMembers.swift).

#ifndef _FOUNDATION_NSURLCOMPONENTS_H_
#define _FOUNDATION_NSURLCOMPONENTS_H_

#include <Foundation/NSObject.h>

#if defined(__OBJC__)

OBJC_VISIBLE
@interface NSURLComponents : NSObject <NSCopying>

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;

@end

#endif

#endif
