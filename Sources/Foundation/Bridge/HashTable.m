// SPDX-License-Identifier: Apache-2.0
// The hash table of the concrete dictionary and set classes (Collections.h). A key goes to the
// bucket of its hash modulo the number of buckets, or the next free one after it, and the table
// grows by the sizes below when it is full, so the keys come out in the order of their buckets,
// which is the order the oracle lists for dictionaries and sets
// (docs/spec/Foundation/NSDictionary.md, A2, A3, T3, T9; docs/spec/Foundation/NSSet.md, A2).
// When the table grows, shrinks or is made again is adapted from CoreFoundation's hash tables
// (swiftlang/swift-corelibs-foundation at swift-6.4.3-RELEASE,
// Sources/CoreFoundation/CFBasicHash.c, __CFBasicHashAddValue and __CFBasicHashRemoveValue).
// The table neither retains nor releases: what it holds is the caller's. It keeps the hash of
// each key: a dictionary's table is made again without sending the keys a message, a set's table
// asks them again when it grows, as the oracle's sets do (docs/spec/Foundation/NSSet.md, N12).

#import <Foundation/NSRange.h>
#import "Collections.h"
#include <stdint.h>
#include <stdlib.h>

// The number of buckets of a hash table and the number of entries it holds before it grows, by
// the index of its size: adapted from the two tables of CoreFoundation's hash tables
// (swiftlang/swift-corelibs-foundation at swift-6.4.3-RELEASE,
// Sources/CoreFoundation/CFBasicHash.c, __CFBasicHashTableSizes and
// __CFBasicHashTableCapacities), as far as a table in memory can reach. The oracle's dictionaries
// list their keys in the order of buckets of tables of 3, 7 and 13 buckets
// (docs/spec/Foundation/NSDictionary.md, A2, A3, T3, T9).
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

static char deletedMarker;
#define Deleted ((id)(void *)&deletedMarker)

BOOL _NashiTableLive(id key) {
    return key != nil && key != Deleted;
}

NSUInteger _NashiTableBuckets(const NashiTable *table) {
    return hashTableBuckets[table->size];
}

NSUInteger _NashiTableHolding(NSUInteger count) {
    NSUInteger index = _NashiHashTableIndexHolding(count);
    if (index == NSNotFound) {
        abort();
    }
    return index;
}

static void *allocated(NSUInteger count, size_t size) {
    if (count == 0) {
        return NULL;
    }
    void *memory = calloc(count, size);
    if (memory == NULL) {
        abort();
    }
    return memory;
}

NSUInteger _NashiTableFind(const NashiTable *table, id key, NashiTablePlace *place) {
    // The key's hash and isEqual: of a stored key are code the table does not own: the one runs
    // before the table is read, and after the other a table changed meanwhile is searched again.
    NSUInteger hash = [key hash];
search:;
    NSUInteger buckets = _NashiTableBuckets(table), changes = table->changes, free = NSNotFound, found = NSNotFound;
    if (buckets > 0) {
        NSUInteger bucket = hash % buckets;
        for (NSUInteger probe = 0; probe < buckets; probe++) {
            id stored = table->keys[bucket];
            if (stored == nil) {
                if (free == NSNotFound) {
                    free = bucket;
                }
                break;
            }
            if (stored == Deleted) {
                if (free == NSNotFound) {
                    free = bucket;
                }
            } else if (stored == key) {
                found = bucket;
                break;
            } else {
                [stored retain];
                BOOL equal = [stored isEqual:key];
                [stored release];
                if (table->changes != changes) {
                    goto search;
                }
                if (equal) {
                    found = bucket;
                    break;
                }
            }
            bucket = bucket + 1 == buckets ? 0 : bucket + 1;
        }
    }
    if (place != NULL) {
        *place = (NashiTablePlace){.hash = hash, .available = free, .changes = changes};
    }
    return found;
}

// The first bucket without an entry from the bucket of `hash` on; the table has one.
static NSUInteger emptyBucket(const NashiTable *table, NSUInteger hash) {
    NSUInteger buckets = _NashiTableBuckets(table), bucket = hash % buckets;
    while (_NashiTableLive(table->keys[bucket])) {
        bucket = bucket + 1 == buckets ? 0 : bucket + 1;
    }
    return bucket;
}

// Fresh, empty buckets of the size `index` for `table`, which gives up the ones it had.
static void makeBuckets(NashiTable *table, NSUInteger index) {
    NSUInteger buckets = hashTableBuckets[index];
    table->keys = allocated(buckets, sizeof(id));
    table->values = allocated(buckets, sizeof(void *));
    table->hashes = allocated(buckets, sizeof(NSUInteger));
    table->size = index;
    table->deleted = 0;
    table->changes++;
}

// Puts the live entries of the `count` buckets into the table, by their hashes.
static void placeEntries(NashiTable *table, id *keys, void **values, NSUInteger *hashes, NSUInteger count) {
    for (NSUInteger old = 0; old < count; old++) {
        if (_NashiTableLive(keys[old])) {
            NSUInteger bucket = emptyBucket(table, hashes[old]);
            table->keys[bucket] = keys[old];
            table->values[bucket] = values[old];
            table->hashes[bucket] = hashes[old];
        }
    }
}

void _NashiTableResize(NashiTable *table, NSUInteger index) {
    NSUInteger oldBuckets = _NashiTableBuckets(table);
    id *oldKeys = table->keys;
    void **oldValues = table->values;
    NSUInteger *oldHashes = table->hashes;
    makeBuckets(table, index);
    placeEntries(table, oldKeys, oldValues, oldHashes, oldBuckets);
    free(oldKeys);
    free(oldValues);
    free(oldHashes);
}

BOOL _NashiTableReserve(NashiTable *table, NSUInteger count) {
    NSUInteger index = _NashiHashTableIndexHolding(count), buckets = index == NSNotFound ? 0 : hashTableBuckets[index];
    if (buckets == 0) {
        return NO;
    }
    id *keys = calloc(buckets, sizeof(id));
    void **values = calloc(buckets, sizeof(void *));
    NSUInteger *hashes = calloc(buckets, sizeof(NSUInteger));
    if (keys == NULL || values == NULL || hashes == NULL) {
        free(keys);
        free(values);
        free(hashes);
        return NO;
    }
    *table = (NashiTable){.size = index, .changes = table->changes + 1, .keys = keys, .values = values, .hashes = hashes};
    return YES;
}

void _NashiTableCopyAtSize(NashiTable *copy, const NashiTable *table, NSUInteger index) {
    *copy = (NashiTable){.count = table->count};
    makeBuckets(copy, index);
    placeEntries(copy, table->keys, table->values, table->hashes, _NashiTableBuckets(table));
}

void _NashiTableCopy(NashiTable *copy, const NashiTable *table) {
    _NashiTableCopyAtSize(copy, table, _NashiTableHolding(table->count));
}

// Puts the entry into the bucket `available`, which is free.
static void store(NashiTable *table, NSUInteger available, id key, void *value, NSUInteger hash) {
    if (table->keys[available] == Deleted) {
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
    if (table->count + 1 > hashTableCapacities[table->size]) {
        _NashiTableResize(table, _NashiTableHolding(table->count + 1));
        available = emptyBucket(table, place->hash);
    } else if (available == NSNotFound) {
        _NashiTableResize(table, table->size);
        available = emptyBucket(table, place->hash);
    }
    store(table, available, key, value, place->hash);
    return YES;
}

// Sends `hash` to every key of the table, in the order of the buckets, and then to `key`, and
// makes the table again at the size `index` by the answers; NO, with the table as it was, when
// an answer changed it. `*keyHash` gets the answer of `key`.
static BOOL rehash(NashiTable *table, NSUInteger index, id key, NSUInteger *keyHash) {
    NSUInteger buckets = _NashiTableBuckets(table), changes = table->changes;
    NSUInteger *hashes = allocated(buckets, sizeof(NSUInteger));
    for (NSUInteger bucket = 0; bucket < buckets; bucket++) {
        id stored = table->keys[bucket];
        if (_NashiTableLive(stored)) {
            [stored retain];
            hashes[bucket] = [stored hash];
            [stored release];
            if (table->changes != changes) {
                free(hashes);
                return NO;
            }
        }
    }
    NSUInteger answer = [key hash];
    if (table->changes != changes) {
        free(hashes);
        return NO;
    }
    free(table->hashes);
    table->hashes = hashes;
    _NashiTableResize(table, index);
    *keyHash = answer;
    return YES;
}

BOOL _NashiSetTableInsert(NashiTable *table, const NashiTablePlace *place, id key, void *value, BOOL fillsBuckets) {
    if (place->changes != table->changes) {
        return NO;
    }
    NSUInteger available = place->available, hash = place->hash, capacity = hashTableCapacities[table->size];
    BOOL grows = fillsBuckets ? table->count == _NashiTableBuckets(table) || table->count > capacity
                              : table->count + 1 > capacity;
    if (_NashiTableBuckets(table) == 0) {
        _NashiTableResize(table, _NashiTableHolding(1));
        available = emptyBucket(table, hash);
    } else if (grows || available == NSNotFound) {
        if (!rehash(table, grows ? _NashiTableHolding(table->count + 1) : table->size, key, &hash)) {
            return NO;
        }
        available = emptyBucket(table, hash);
    }
    store(table, available, key, value, hash);
    if (table->deleted > 0 && table->count + table->deleted == _NashiTableBuckets(table)) {
        _NashiTableResize(table, table->size);
    }
    return YES;
}

void _NashiSetTableRemove(NashiTable *table, NSUInteger bucket) {
    table->keys[bucket] = Deleted;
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

void _NashiTableEmpty(NashiTable *table, void (*release)(id key, void *value)) {
    NSUInteger buckets = _NashiTableBuckets(table);
    id *keys = table->keys;
    void **values = table->values;
    free(table->hashes);
    *table = (NashiTable){.changes = table->changes + 1};
    for (NSUInteger bucket = 0; bucket < buckets; bucket++) {
        if (_NashiTableLive(keys[bucket])) {
            release(keys[bucket], values[bucket]);
        }
    }
    free(keys);
    free(values);
}

NSUInteger _NashiTableRead(const NashiTable *table, NSUInteger *next, id *keys, void **values, NSUInteger length) {
    NSUInteger buckets = _NashiTableBuckets(table), bucket = *next, written = 0;
    while (written < length && bucket < buckets) {
        if (_NashiTableLive(table->keys[bucket])) {
            if (keys != NULL) {
                keys[written] = table->keys[bucket];
            }
            if (values != NULL) {
                values[written] = table->values[bucket];
            }
            written++;
        }
        bucket++;
    }
    *next = bucket;
    return written;
}
