// SPDX-License-Identifier: Apache-2.0
// The array classes, declared from https://developer.apple.com/documentation/foundation/nsarray
// and https://developer.apple.com/documentation/foundation/nsmutablearray and the pages of their
// members (docs/spec/Foundation/NSArray.md). Each class is the abstract head of a class
// cluster: NSArray's primitive members are `count` and `objectAtIndex:`, NSMutableArray adds
// `insertObject:atIndex:`, `removeObjectAtIndex:`, `addObject:`, `removeLastObject` and
// `replaceObjectAtIndex:withObject:`, and every other member works through them (D4).
//
// What Objective-C cannot express here is Swift's own (Sources/Foundation/Array/Array.swift):
// the members that take a block, an IndexSet, a Comparator or Data, the members the pages give
// only to Swift (`init(arrayLiteral:)`, `init(objects:)`, `init(array:)` of an NSArray,
// `makeIterator()`), the members that need NSString's path and text members, the members
// that write and read property-list files, and `init(coder:)`, which waits for a class the target
// lacks.
//
// The option set of the binary search is declared from
// https://developer.apple.com/documentation/foundation/nsbinarysearchingoptions; Swift imports
// it as a structure conforming to OptionSet. The raw values are those the oracle recorded
// (docs/spec/Foundation/NSArray.md, O1).
//
// Swift converts between NSArray and Array by the conformance of Array to _ObjectiveCBridgeable
// (ThirdParty/swift-overlay/Sources/Foundation/Bridging.swift); `swift_bridge` makes the importer write an Array
// where a declaration of Objective-C names the class.

#ifndef _FOUNDATION_NSARRAY_H_
#define _FOUNDATION_NSARRAY_H_

#include <Foundation/NSFastEnumeration.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>
#include <Foundation/NSString.h>

typedef enum __attribute__((flag_enum, enum_extensibility(open))) NSBinarySearchingOptions : NSUInteger NSBinarySearchingOptions;
enum NSBinarySearchingOptions : NSUInteger {
    NSBinarySearchingFirstEqual = (1UL << 8),
    NSBinarySearchingLastEqual = (1UL << 9),
    NSBinarySearchingInsertionIndex = (1UL << 10),
};

#if defined(__OBJC__)

@class NSEnumerator<ObjectType>;

OBJC_VISIBLE
__attribute__((swift_bridge("Swift.Array")))
@interface NSArray<__covariant ObjectType> : NSObject <NSCopying, NSMutableCopying, NSFastEnumeration>

@property (readonly) NSUInteger count;
- (nonnull ObjectType)objectAtIndex:(NSUInteger)index;

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithObjects:(const ObjectType _Nonnull [_Nullable])objects count:(NSUInteger)cnt NS_DESIGNATED_INITIALIZER;

- (nonnull instancetype)initWithObject:(nonnull ObjectType)anObject;
- (nonnull instancetype)initWithArray:(nonnull NSArray<ObjectType> *)array;
- (nonnull instancetype)initWithArray:(nonnull NSArray<ObjectType> *)array copyItems:(BOOL)flag;
// The array a file holds, for the initializers of Swift that read one: an NSArray is `contents`
// itself, and an instance of any other class gets its elements. No public declaration.
- (nonnull instancetype)initWithNashiContents:(nonnull id)contents __attribute__((swift_private));

- (BOOL)containsObject:(nonnull ObjectType)anObject __attribute__((swift_name("contains(_:)")));
@property (nullable, nonatomic, readonly) ObjectType firstObject;
@property (nullable, nonatomic, readonly) ObjectType lastObject;
- (nonnull ObjectType)objectAtIndexedSubscript:(NSUInteger)idx;
- (nonnull NSEnumerator<ObjectType> *)objectEnumerator;
- (nonnull NSEnumerator<ObjectType> *)reverseObjectEnumerator;

- (NSUInteger)indexOfObject:(nonnull ObjectType)anObject __attribute__((swift_name("index(of:)")));
- (NSUInteger)indexOfObject:(nonnull ObjectType)anObject inRange:(NSRange)range __attribute__((swift_name("index(of:in:)")));
- (NSUInteger)indexOfObjectIdenticalTo:(nonnull ObjectType)anObject __attribute__((swift_name("indexOfObjectIdentical(to:)")));
- (NSUInteger)indexOfObjectIdenticalTo:(nonnull ObjectType)anObject inRange:(NSRange)range __attribute__((swift_name("indexOfObjectIdentical(to:in:)")));

- (nullable ObjectType)firstObjectCommonWithArray:(nonnull NSArray<ObjectType> *)otherArray __attribute__((swift_name("firstObjectCommon(with:)")));
- (BOOL)isEqualToArray:(nonnull NSArray<ObjectType> *)otherArray __attribute__((swift_name("isEqual(to:)")));

- (nonnull NSArray<ObjectType> *)arrayByAddingObject:(nonnull ObjectType)anObject __attribute__((swift_name("adding(_:)")));
- (nonnull NSArray<ObjectType> *)arrayByAddingObjectsFromArray:(nonnull NSArray<ObjectType> *)otherArray __attribute__((swift_name("addingObjects(from:)")));
- (nonnull NSArray<ObjectType> *)subarrayWithRange:(NSRange)range __attribute__((swift_name("subarray(with:)")));

- (nonnull NSArray<ObjectType> *)sortedArrayUsingSelector:(nonnull SEL)comparator __attribute__((swift_name("sortedArray(using:)")));

- (nonnull NSString *)descriptionWithLocale:(nullable id)locale;
- (nonnull NSString *)descriptionWithLocale:(nullable id)locale indent:(NSUInteger)level;

- (nonnull id)valueForKey:(nonnull NSString *)key;
- (void)setValue:(nullable id)value forKey:(nonnull NSString *)key;

@end

// Swift imports the class as itself: only NSArray is bridged to Array.
OBJC_VISIBLE
@interface NSMutableArray<ObjectType> : NSArray<ObjectType>

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithCapacity:(NSUInteger)numItems NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithObjects:(const ObjectType _Nonnull [_Nullable])objects count:(NSUInteger)cnt NS_DESIGNATED_INITIALIZER;

- (void)addObject:(nonnull ObjectType)anObject __attribute__((swift_name("add(_:)")));
- (void)insertObject:(nonnull ObjectType)anObject atIndex:(NSUInteger)index __attribute__((swift_name("insert(_:at:)")));
- (void)removeLastObject;
- (void)removeObjectAtIndex:(NSUInteger)index __attribute__((swift_name("removeObject(at:)")));
- (void)replaceObjectAtIndex:(NSUInteger)index withObject:(nonnull ObjectType)anObject __attribute__((swift_name("replaceObject(at:with:)")));

- (void)addObjectsFromArray:(nonnull NSArray<ObjectType> *)otherArray __attribute__((swift_name("addObjects(from:)")));
- (void)removeAllObjects;
- (void)removeObject:(nonnull ObjectType)anObject __attribute__((swift_name("remove(_:)")));
- (void)removeObject:(nonnull ObjectType)anObject inRange:(NSRange)range __attribute__((swift_name("remove(_:in:)")));
- (void)removeObjectIdenticalTo:(nonnull ObjectType)anObject __attribute__((swift_name("removeObject(identicalTo:)")));
- (void)removeObjectIdenticalTo:(nonnull ObjectType)anObject inRange:(NSRange)range __attribute__((swift_name("removeObject(identicalTo:in:)")));
- (void)removeObjectsInArray:(nonnull NSArray<ObjectType> *)otherArray __attribute__((swift_name("removeObjects(in:)")));
- (void)removeObjectsInRange:(NSRange)range __attribute__((swift_name("removeObjects(in:)")));
- (void)replaceObjectsInRange:(NSRange)range withObjectsFromArray:(nonnull NSArray<ObjectType> *)otherArray range:(NSRange)otherRange
    __attribute__((swift_name("replaceObjects(in:withObjectsFrom:range:)")));
- (void)replaceObjectsInRange:(NSRange)range withObjectsFromArray:(nonnull NSArray<ObjectType> *)otherArray
    __attribute__((swift_name("replaceObjects(in:withObjectsFrom:)")));
- (void)setArray:(nonnull NSArray<ObjectType> *)otherArray __attribute__((swift_name("setArray(_:)")));
- (void)exchangeObjectAtIndex:(NSUInteger)idx1 withObjectAtIndex:(NSUInteger)idx2 __attribute__((swift_name("exchangeObject(at:withObjectAt:)")));
- (void)setObject:(nonnull ObjectType)obj atIndexedSubscript:(NSUInteger)idx;

- (void)sortUsingSelector:(nonnull SEL)comparator __attribute__((swift_name("sort(using:)")));

@end

#endif

#endif
