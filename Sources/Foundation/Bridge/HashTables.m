// SPDX-License-Identifier: Apache-2.0
// The sizes of the hash tables of the dictionary classes (Collections.h): the number of buckets
// of a table and the number of entries it holds before it grows, by the index of its size,
// adapted from the two tables of CoreFoundation's hash tables
// (swiftlang/swift-corelibs-foundation at swift-6.4.3-RELEASE,
// Sources/CoreFoundation/CFBasicHash.c, __CFBasicHashTableSizes and
// __CFBasicHashTableCapacities), as far as a table in memory can reach. The oracle's
// dictionaries list their keys in the order of buckets of tables of 3, 7 and 13 buckets
// (docs/spec/Foundation/NSDictionary.md, A2, A3, T3, T9).

#import <Foundation/NSRange.h>
#import "Collections.h"

static const NSUInteger hashTableBuckets[] = {
    0, 3, 7, 13, 23, 41, 71, 127, 191, 251, 383, 631, 1087, 1723, 2803, 4523, 7351, 11959, 19447,
    31231, 50683, 81919, 132607, 214519, 346607, 561109, 907759, 1468927, 2376191, 3845119,
    6221311, 10066421, 16287743, 26354171, 42641881, 68996069, 111638519, 180634607, 292272623,
    472907251, 765180413UL, 1238087663UL, 2003267557UL, 3241355263UL, 5244622819UL,
};
static const NSUInteger hashTableCapacities[] = {
    0, 3, 6, 11, 19, 32, 52, 85, 118, 155, 237, 390, 672, 1065, 1732, 2795, 4543, 7391, 12019,
    19302, 31324, 50629, 81956, 132580, 214215, 346784, 561026, 907847, 1468567, 2376414,
    3844982, 6221390, 10066379, 16287773, 26354132, 42641916, 68996399, 111638327, 180634415,
    292272755, 472907503UL, 765180257UL, 1238087439UL, 2003267722UL, 3241355160UL,
};
enum { HashTableSizes = sizeof(hashTableBuckets) / sizeof(hashTableBuckets[0]) };

NSUInteger _NashiHashTableBuckets(NSUInteger index) {
    return hashTableBuckets[index];
}

NSUInteger _NashiHashTableCapacity(NSUInteger index) {
    return hashTableCapacities[index];
}

NSUInteger _NashiHashTableIndexHolding(NSUInteger count) {
    for (NSUInteger index = 0; index < HashTableSizes; index++) {
        if (count <= hashTableCapacities[index]) {
            return index;
        }
    }
    return NSNotFound;
}
