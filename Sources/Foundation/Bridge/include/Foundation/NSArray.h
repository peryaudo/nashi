// SPDX-License-Identifier: Apache-2.0
// The array class as far as the bridge between it and Swift's Array needs it, declared from
// https://developer.apple.com/documentation/foundation/nsarray: the two primitive methods of
// the class cluster, the initializer of an empty array, copying, and enumeration by `for ... in`. A subclass overrides
// `count` and `objectAtIndex:`; every other member here works through those two. The other
// members of the class are not declared.
//
// NSMutableArray is declared from https://developer.apple.com/documentation/foundation/nsmutablearray
// with its two initializers and its five primitive methods. Of those the empty initializer is
// implemented; the others are unimplemented, as is the rest of the class.
//
// Swift converts between the class and Array by the conformance of Array to
// _ObjectiveCBridgeable (Bridging.swift); `swift_bridge` makes the importer write an Array
// where a declaration of Objective-C names the class.

#ifndef _FOUNDATION_NSARRAY_H_
#define _FOUNDATION_NSARRAY_H_

#include <Foundation/NSFastEnumeration.h>
#include <Foundation/NSObject.h>

#if defined(__OBJC__)

OBJC_VISIBLE
__attribute__((swift_bridge("Swift.Array")))
@interface NSArray<__covariant ObjectType> : NSObject <NSCopying, NSFastEnumeration>

@property (readonly) NSUInteger count;
- (nonnull ObjectType)objectAtIndex:(NSUInteger)index;

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;

@end

// Swift imports the class as itself: only NSArray is bridged to Array.
OBJC_VISIBLE
@interface NSMutableArray<ObjectType> : NSArray<ObjectType>

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithCapacity:(NSUInteger)numItems NS_DESIGNATED_INITIALIZER;

- (void)addObject:(nonnull ObjectType)anObject;
- (void)insertObject:(nonnull ObjectType)anObject atIndex:(NSUInteger)index;
- (void)removeLastObject;
- (void)removeObjectAtIndex:(NSUInteger)index;
- (void)replaceObjectAtIndex:(NSUInteger)index withObject:(nonnull ObjectType)anObject;

@end

#endif

#endif
