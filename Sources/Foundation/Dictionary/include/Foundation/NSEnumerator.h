// SPDX-License-Identifier: Apache-2.0
// The enumerator class, declared from https://developer.apple.com/documentation/foundation/nsenumerator:
// an object that hands out the objects of a collection one at a time and cannot be reset.
// NSEnumerator itself is abstract; a subclass overrides `nextObject`, and `allObjects` and fast
// enumeration work through it. Swift's side of the class (`makeIterator()`, Sequence) and the
// iterator NSFastEnumerationIterator are in Sources/Foundation/Dictionary/Enumeration.swift.
//
// The two option sets that the enumeration and sorting members of the collections take,
// declared from https://developer.apple.com/documentation/foundation/nsenumerationoptions and
// https://developer.apple.com/documentation/foundation/nssortoptions; Swift imports each as a
// structure conforming to OptionSet. The raw values are those the oracle recorded
// (docs/spec/Foundation/NSDictionary.md, O1).

#ifndef _FOUNDATION_NSENUMERATOR_H_
#define _FOUNDATION_NSENUMERATOR_H_

#include <Foundation/NSArray.h>
#include <Foundation/NSFastEnumeration.h>
#include <Foundation/NSObject.h>

typedef enum __attribute__((flag_enum, enum_extensibility(open))) NSEnumerationOptions : NSUInteger NSEnumerationOptions;
enum NSEnumerationOptions : NSUInteger {
    NSEnumerationConcurrent = (1UL << 0),
    NSEnumerationReverse = (1UL << 1),
};

typedef enum __attribute__((flag_enum, enum_extensibility(open))) NSSortOptions : NSUInteger NSSortOptions;
enum NSSortOptions : NSUInteger {
    NSSortConcurrent = (1UL << 0),
    NSSortStable = (1UL << 4),
};

#if defined(__OBJC__)

OBJC_VISIBLE
@interface NSEnumerator<ObjectType> : NSObject <NSFastEnumeration>

- (nullable ObjectType)nextObject;

@property (readonly, copy, nonnull) NSArray<ObjectType> *allObjects;

@end

#endif

#endif
