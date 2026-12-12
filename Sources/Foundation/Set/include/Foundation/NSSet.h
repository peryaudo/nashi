// SPDX-License-Identifier: Apache-2.0
// The set classes, declared from https://developer.apple.com/documentation/foundation/nsset,
// https://developer.apple.com/documentation/foundation/nsmutableset,
// https://developer.apple.com/documentation/foundation/nscountedset and the pages of their members
// (docs/spec/Foundation/NSSet.md). NSSet and NSMutableSet are the abstract heads of a class
// cluster: NSSet's primitive members are `initWithObjects:count:`, `count`, `member:` and
// `objectEnumerator`, NSMutableSet adds `addObject:` and `removeObject:`, and every other member
// works through them (D5). NSCountedSet is a concrete class.
//
// What Objective-C cannot express is Swift's own (Sources/Foundation/Set/Set.swift): the members
// the pages give only to Swift (`init(objects:)`, `init(arrayLiteral:)`, `init(set:)` taking an
// NSSet, `makeIterator()`, `underestimatedCount`, `customMirror`) and the members that take a
// closure, which Swift reaches through the methods of blocks below.
//
// Swift converts between NSSet and Set by the conformance of Set to _ObjectiveCBridgeable
// (ThirdParty/swift-overlay/Sources/Foundation/Bridging.swift); `swift_bridge` makes the importer write
// `Set<AnyHashable>` where a declaration names the class.

#ifndef _FOUNDATION_NSSET_H_
#define _FOUNDATION_NSSET_H_

#include <Foundation/NSArray.h>
#include <Foundation/NSEnumerator.h>
#include <Foundation/NSFastEnumeration.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>

#if defined(__OBJC__)

OBJC_VISIBLE
__attribute__((swift_bridge("Swift.Set")))
@interface NSSet<__covariant ObjectType> : NSObject <NSCopying, NSMutableCopying, NSFastEnumeration>

@property (readonly) NSUInteger count;
- (nullable ObjectType)member:(nonnull ObjectType)object __attribute__((swift_name("member(_:)")));
- (nonnull NSEnumerator<ObjectType> *)objectEnumerator;

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithObjects:(const ObjectType _Nonnull [_Nullable])objects count:(NSUInteger)cnt NS_DESIGNATED_INITIALIZER;

+ (nonnull instancetype)setWithObjects:(const ObjectType _Nonnull [_Nonnull])objects count:(NSUInteger)cnt;
- (nonnull instancetype)initWithObject:(nonnull ObjectType)object;
- (nonnull instancetype)initWithArray:(nonnull NSArray<ObjectType> *)array;
- (nonnull instancetype)initWithSet:(nonnull NSSet<ObjectType> *)set;
- (nonnull instancetype)initWithSet:(nonnull NSSet<ObjectType> *)set copyItems:(BOOL)flag;

@property (readonly, copy, nonnull) NSArray<ObjectType> *allObjects;
- (nullable ObjectType)anyObject;
- (BOOL)containsObject:(nonnull ObjectType)anObject __attribute__((swift_name("contains(_:)")));

- (BOOL)isSubsetOfSet:(nonnull NSSet<ObjectType> *)otherSet __attribute__((swift_name("isSubset(of:)")));
- (BOOL)intersectsSet:(nonnull NSSet<ObjectType> *)otherSet __attribute__((swift_name("intersects(_:)")));
- (BOOL)isEqualToSet:(nonnull NSSet<ObjectType> *)otherSet __attribute__((swift_name("isEqual(to:)")));

- (nonnull NSSet<ObjectType> *)setByAddingObject:(nonnull ObjectType)anObject __attribute__((swift_name("adding(_:)")));
- (nonnull NSSet<ObjectType> *)setByAddingObjectsFromSet:(nonnull NSSet<ObjectType> *)other __attribute__((swift_name("addingObjects(from:)")));
- (nonnull NSSet<ObjectType> *)setByAddingObjectsFromArray:(nonnull NSArray<ObjectType> *)other __attribute__((swift_name("addingObjects(from:)")));

- (nonnull id)valueForKey:(nonnull NSString *)key;
- (void)setValue:(nullable id)value forKey:(nonnull NSString *)key;

- (nonnull NSString *)descriptionWithLocale:(nullable id)locale;

// A client compiled without blocks sees the rest of the class. Swift sees the four methods
// through Set.swift.
#if __BLOCKS__
- (void)enumerateObjectsUsingBlock:(void (__attribute__((noescape)) ^ _Nonnull)(ObjectType _Nonnull obj, BOOL * _Nonnull stop))block
    __attribute__((swift_private));
- (void)enumerateObjectsWithOptions:(NSEnumerationOptions)opts
                         usingBlock:(void (__attribute__((noescape)) ^ _Nonnull)(ObjectType _Nonnull obj, BOOL * _Nonnull stop))block
    __attribute__((swift_private));
- (nonnull NSSet<ObjectType> *)objectsPassingTest:(BOOL (__attribute__((noescape)) ^ _Nonnull)(ObjectType _Nonnull obj, BOOL * _Nonnull stop))predicate
    __attribute__((swift_private));
- (nonnull NSSet<ObjectType> *)objectsWithOptions:(NSEnumerationOptions)opts
                                      passingTest:(BOOL (__attribute__((noescape)) ^ _Nonnull)(ObjectType _Nonnull obj, BOOL * _Nonnull stop))predicate
    __attribute__((swift_private));
#endif

@end

// Swift imports the class as itself: only NSSet is bridged to Set.
OBJC_VISIBLE
@interface NSMutableSet<ObjectType> : NSSet<ObjectType>

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithCapacity:(NSUInteger)numItems NS_DESIGNATED_INITIALIZER;

- (void)addObject:(nonnull ObjectType)object __attribute__((swift_name("add(_:)")));
- (void)removeObject:(nonnull ObjectType)object __attribute__((swift_name("remove(_:)")));

- (void)addObjectsFromArray:(nonnull NSArray<ObjectType> *)array __attribute__((swift_name("addObjects(from:)")));
- (void)removeAllObjects;
- (void)unionSet:(nonnull NSSet<ObjectType> *)otherSet __attribute__((swift_name("union(_:)")));
- (void)minusSet:(nonnull NSSet<ObjectType> *)otherSet __attribute__((swift_name("minus(_:)")));
- (void)intersectSet:(nonnull NSSet<ObjectType> *)otherSet __attribute__((swift_name("intersect(_:)")));
- (void)setSet:(nonnull NSSet<ObjectType> *)otherSet __attribute__((swift_name("setSet(_:)")));

@end

OBJC_VISIBLE
@interface NSCountedSet<ObjectType> : NSMutableSet<ObjectType>

- (nonnull instancetype)initWithCapacity:(NSUInteger)numItems NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithArray:(nonnull NSArray<ObjectType> *)array;
- (nonnull instancetype)initWithSet:(nonnull NSSet<ObjectType> *)set;

- (NSUInteger)countForObject:(nonnull ObjectType)object __attribute__((swift_name("count(for:)")));
- (nonnull NSEnumerator<ObjectType> *)objectEnumerator;
- (void)addObject:(nonnull ObjectType)object __attribute__((swift_name("add(_:)")));
- (void)removeObject:(nonnull ObjectType)object __attribute__((swift_name("remove(_:)")));

@end

#endif

#endif
