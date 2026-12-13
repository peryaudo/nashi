// SPDX-License-Identifier: Apache-2.0
// The designated initializers and reference primitives of Foundation/IndexPath.

#ifndef _FOUNDATION_NSINDEXPATH_H_
#define _FOUNDATION_NSINDEXPATH_H_

#include <Foundation/NSCoder.h>
#include <Foundation/NSRange.h>

#if defined(__OBJC__)

// NSCoding is defined in the Swift overlay. This protocol gives the Clang
// importer the initializer requirement when it imports the class.
__attribute__((availability(swift, unavailable)))
@protocol _NashiIndexPathCodingInitializer
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder;
@end

OBJC_VISIBLE
@interface NSIndexPath : NSObject <NSCopying, _NashiIndexPathCodingInitializer>

- (nonnull instancetype)init;
- (nonnull instancetype)initWithIndex:(NSInteger)index;
- (nonnull instancetype)initWithIndexes:(const NSInteger *_Nullable)indexes
                                length:(NSInteger)length NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder NS_DESIGNATED_INITIALIZER;

- (void)encodeWithCoder:(nonnull NSCoder *)coder;
@property (class, readonly) BOOL supportsSecureCoding;
@property (readonly) NSInteger length;
- (NSInteger)indexAtPosition:(NSInteger)position __attribute__((swift_name("index(atPosition:)")));
- (void)getIndexes:(NSInteger *_Nonnull)indexes range:(NSRange)positionRange;
- (void)getIndexes:(NSInteger *_Nonnull)indexes __attribute__((availability(ios, introduced=2.0, deprecated=27.3)));

@end

#endif
#endif
