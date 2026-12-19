// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nscache
#ifndef _FOUNDATION_NSCACHE_H_
#define _FOUNDATION_NSCACHE_H_

#include <Foundation/NSObject.h>

#if defined(__OBJC__)
OBJC_VISIBLE
@interface NSCache<KeyType, ObjectType> : NSObject
@end
#endif

#endif
