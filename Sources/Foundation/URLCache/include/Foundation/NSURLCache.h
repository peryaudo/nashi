// SPDX-License-Identifier: Apache-2.0
#ifndef _FOUNDATION_NSURLCACHE_H_
#define _FOUNDATION_NSURLCACHE_H_

#include <Foundation/NSObject.h>

#if defined(__OBJC__)
// The open enumeration preserves unnamed raw values (URLCache.md, U1).
typedef enum __attribute__((enum_extensibility(open))) NSURLCacheStoragePolicy : NSUInteger NSURLCacheStoragePolicy;
enum NSURLCacheStoragePolicy : NSUInteger {
    NSURLCacheStorageAllowed = 0,
    NSURLCacheStorageAllowedInMemoryOnly = 1,
    NSURLCacheStorageNotAllowed = 2,
};
#endif

#endif
