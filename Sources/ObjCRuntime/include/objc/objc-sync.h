// SPDX-License-Identifier: Apache-2.0
// The functions behind @synchronized, declared from
// https://developer.apple.com/documentation/objectivec/objc_sync_enter,
// https://developer.apple.com/documentation/objectivec/objc_sync_exit and
// https://developer.apple.com/documentation/objectivec/objective-c-enums.
// The last page names the two results and states no values: the values are the numbers the
// runtime library returns, facts read in Apple's objc4 sources (runtime/objc-sync.h), not a
// text taken from them. The pages of the two functions state no Swift declaration; they are
// left available to Swift here, since the pages do not say that they are unavailable.

#ifndef NASHI_OBJC_OBJC_SYNC_H
#define NASHI_OBJC_OBJC_SYNC_H

#include <objc/objc.h>

OBJC_EXPORT int objc_sync_enter(id _Nonnull obj);  // iOS 2.0
OBJC_EXPORT int objc_sync_exit(id _Nonnull obj);  // iOS 2.0

enum {
    OBJC_SYNC_SUCCESS = 0,
    OBJC_SYNC_NOT_OWNING_THREAD_ERROR = -1
};

#endif
