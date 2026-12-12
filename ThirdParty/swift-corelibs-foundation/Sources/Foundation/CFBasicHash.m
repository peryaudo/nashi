// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The sizes of a hash table, when it grows, shrinks or is made again, and what that does. Adapted
// from swiftlang/swift-corelibs-foundation at the tag swift-6.4.3-RELEASE:
// `__CFBasicHashTableSizes`, `__CFBasicHashTableCapacities`,
// `__CFBasicHashGetNumBucketsIndexForCapacity`, `CFBasicHashGetNumBuckets`,
// `CFBasicHashGetCapacity`, `__CFBasicHashRehash`, `__CFBasicHashAddValue` and
// `__CFBasicHashRemoveValue` of `Sources/CoreFoundation/CFBasicHash.c`. Changed by Nashi: written
// for the table of Nashi's Collections.h, which neither retains nor releases, always keeps the
// hash of a key, and goes to the next bucket when one is taken; the sizes end with those a table
// in memory can reach; and an insertion whose place an earlier change made stale is refused. The
// search, and the rules by which the oracle's sets differ, are in Nashi's HashTable.m. The oracle's
// answers are in docs/spec/Foundation/NSDictionary.md (A2, A3, T3, T9) and
// docs/spec/Foundation/NSSet.md (A2).

#import <Foundation/NSRange.h>
#import "Bridge/Collections.h"
#include <stdint.h>
#include <stdlib.h>

// The number of buckets of a hash table and the number of entries it holds before it grows, by
// the index of its size.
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

NSUInteger _NashiHashTableIndexHolding(NSUInteger count) {
    for (NSUInteger index = 0; index < HashTableSizes; index++) {
        if (count <= hashTableCapacities[index]) {
            return index;
        }
    }
    return NSNotFound;
}

NSUInteger _NashiTableHolding(NSUInteger count) {
    NSUInteger index = _NashiHashTableIndexHolding(count);
    if (index == NSNotFound) {
        abort();
    }
    return index;
}

NSUInteger _NashiTableBuckets(const NashiTable *table) {
    return hashTableBuckets[table->size];
}

NSUInteger _NashiTableCapacity(const NashiTable *table) {
    return hashTableCapacities[table->size];
}

void *_NashiTableMemory(NSUInteger count, size_t size) {
    if (count == 0) {
        return NULL;
    }
    void *memory = calloc(count, size);
    if (memory == NULL) {
        abort();
    }
    return memory;
}

// The first bucket without an entry from the bucket of `hash` on; the table has one.
static NSUInteger emptyBucket(const NashiTable *table, NSUInteger hash) {
    NSUInteger buckets = _NashiTableBuckets(table), bucket = hash % buckets;
    while (_NashiTableLive(table->keys[bucket])) {
        bucket = bucket + 1 == buckets ? 0 : bucket + 1;
    }
    return bucket;
}

void _NashiTableFill(NashiTable *table, NSUInteger index, const NashiTable *entries) {
    NSUInteger buckets = hashTableBuckets[index], oldBuckets = _NashiTableBuckets(entries);
    table->keys = _NashiTableMemory(buckets, sizeof(id));
    table->values = _NashiTableMemory(buckets, sizeof(void *));
    table->hashes = _NashiTableMemory(buckets, sizeof(NSUInteger));
    table->size = index;
    table->deleted = 0;
    table->changes++;
    for (NSUInteger old = 0; old < oldBuckets; old++) {
        if (_NashiTableLive(entries->keys[old])) {
            NSUInteger bucket = emptyBucket(table, entries->hashes[old]);
            table->keys[bucket] = entries->keys[old];
            table->values[bucket] = entries->values[old];
            table->hashes[bucket] = entries->hashes[old];
        }
    }
}

void _NashiTableResize(NashiTable *table, NSUInteger index) {
    NashiTable old = *table;
    _NashiTableFill(table, index, &old);
    free(old.keys);
    free(old.values);
    free(old.hashes);
}

void _NashiTableStore(NashiTable *table, NSUInteger available, id key, void *value, NSUInteger hash) {
    if (available == NSNotFound) {
        available = emptyBucket(table, hash);
    }
    if (table->keys[available] == NashiTableRemovedKey) {
        table->deleted--;
    }
    table->keys[available] = key;
    table->values[available] = value;
    table->hashes[available] = hash;
    table->count++;
    table->changes++;
}

BOOL _NashiTableInsert(NashiTable *table, const NashiTablePlace *place, id key, void *value) {
    if (place->changes != table->changes) {
        return NO;
    }
    NSUInteger available = place->available;
    if (table->count + 1 > _NashiTableCapacity(table)) {
        _NashiTableResize(table, _NashiTableHolding(table->count + 1));
        available = NSNotFound;
    } else if (available == NSNotFound) {
        _NashiTableResize(table, table->size);
    }
    _NashiTableStore(table, available, key, value, place->hash);
    return YES;
}

void _NashiSetTableRemove(NashiTable *table, NSUInteger bucket) {
    table->keys[bucket] = NashiTableRemovedKey;
    table->values[bucket] = NULL;
    table->count--;
    table->deleted++;
    table->changes++;
}

void _NashiTableRemove(NashiTable *table, NSUInteger bucket) {
    _NashiSetTableRemove(table, bucket);
    NSUInteger buckets = _NashiTableBuckets(table);
    if (table->size > 2 && table->count < hashTableCapacities[table->size - 2]) {
        _NashiTableResize(table, _NashiTableHolding(table->count));
    } else if (buckets >= 20 && table->deleted >= buckets / 4) {
        _NashiTableResize(table, table->size);
    }
}
