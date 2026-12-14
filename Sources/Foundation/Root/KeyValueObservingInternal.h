// SPDX-License-Identifier: Apache-2.0
#import <Foundation/NSKeyValueObserving.h>

@class NSIndexSet;
extern SEL _NashiKeySelector(NSString *, const char *, _Bool, const char *);
extern _Bool _NashiKVOBeginAutomatic(NSObject *, NSString *, NSUInteger, NSIndexSet *,
                                   NSUInteger, NSSet *);
extern void _NashiKVOEnd(NSObject *, NSString *);
extern void _NashiKVOSuppress(NSObject *, NSString *, _Bool);
extern _Bool _NashiKVOHasAutomatic(NSObject *, NSString *);
