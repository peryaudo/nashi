// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nscache
// https://developer.apple.com/documentation/foundation/nscachedelegate
#ifndef _FOUNDATION_NSCACHE_H_
#define _FOUNDATION_NSCACHE_H_

#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>

#if defined(__OBJC__)
@class NSCache<KeyType, ObjectType>;

@protocol NSCacheDelegate <NSObject>
@optional
- (void)cache:(nonnull NSCache *)cache willEvictObject:(nonnull id)obj;
@end

OBJC_VISIBLE
@interface NSCache<KeyType, ObjectType> : NSObject
@property (nonnull, copy) NSString *name;
@property (nullable, assign) id<NSCacheDelegate> delegate;
@property NSInteger totalCostLimit;
@property NSInteger countLimit;
@property BOOL evictsObjectsWithDiscardedContent;

- (nonnull instancetype)init;
- (nullable ObjectType)objectForKey:(nonnull KeyType)key;
- (void)setObject:(nonnull ObjectType)obj forKey:(nonnull KeyType)key;
- (void)setObject:(nonnull ObjectType)obj forKey:(nonnull KeyType)key cost:(NSInteger)g;
- (void)removeObjectForKey:(nonnull KeyType)key;
- (void)removeAllObjects;
@end
#endif

#endif
