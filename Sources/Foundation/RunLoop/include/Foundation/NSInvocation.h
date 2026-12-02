// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsinvocation: the class as the type of a
// parameter of two members of Timer and nothing more; none of its members is declared. The page
// has no Swift declaration, and the Swift compiler lets no Swift source name the class. Timer is
// written in Swift, so its two members name the class by the second name below, which is
// Nashi's own and no part of the API.

#ifndef _FOUNDATION_NSINVOCATION_H_
#define _FOUNDATION_NSINVOCATION_H_

#import <Foundation/NSObject.h>

#if defined(__OBJC__)

OBJC_VISIBLE
@interface NSInvocation : NSObject
@end

typedef NSInvocation *_NashiInvocation;

#endif

#endif
