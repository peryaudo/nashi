// SPDX-License-Identifier: Apache-2.0
// The head of the URL components class, declared from
// https://developer.apple.com/documentation/foundation/nsurlcomponents and
// https://developer.apple.com/documentation/foundation/nscopying/copy(with:)
// (docs/spec/Foundation/URLComponents.md, A28 and A33). This Objective-C class allocates
// instances of its Swift subclass `_NSSwiftURLComponents` (URLComponentsBridging.swift).
// The other members are declared in NSURLComponentsMembers.swift.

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
