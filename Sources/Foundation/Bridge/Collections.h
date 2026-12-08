// SPDX-License-Identifier: Apache-2.0
// What the Objective-C sources of Foundation share about the collection classes and the hash of
// a string, inside the library: none of it is a public declaration.

#ifndef NASHI_FOUNDATION_COLLECTIONS_H
#define NASHI_FOUNDATION_COLLECTIONS_H

#import <Foundation/NSArray.h>
#include <stdint.h>

// An immutable array of the first `count` objects at `objects`, each retained; the caller owns
// the array (NSArray.m).
__attribute__((visibility("hidden")))
NSArray *_Nonnull _NashiNewArray(const id _Nonnull *_Nullable objects, NSUInteger count);

// The description of `array` with `locale`, `level` levels in, as NSArray's
// `descriptionWithLocale:indent:` answers it; autoreleased (NSDictionary.m, which describes
// dictionaries in the same form).
__attribute__((visibility("hidden")))
NSString *_Nonnull _NashiDescriptionOfArray(NSArray *_Nonnull array, id _Nullable locale, NSUInteger level);

// The sizes of the hash tables of the dictionary classes, by an index that grows with the table
// (HashTables.m): how many buckets a table of that index has, and how many entries it holds before
// it grows. The index 0 is the table without buckets.
__attribute__((visibility("hidden")))
NSUInteger _NashiHashTableBuckets(NSUInteger index);
__attribute__((visibility("hidden")))
NSUInteger _NashiHashTableCapacity(NSUInteger index);
// The smallest index whose table holds `count` entries, or NSNotFound when no table does.
__attribute__((visibility("hidden")))
NSUInteger _NashiHashTableIndexHolding(NSUInteger count);

// The hash of a string of `length` bytes of ASCII, the same number as `hash` of an NSString of
// those characters (NSString.m).
__attribute__((visibility("hidden")))
NSUInteger _NashiHashOfASCII(const uint8_t *_Nonnull bytes, NSUInteger length);

#endif
