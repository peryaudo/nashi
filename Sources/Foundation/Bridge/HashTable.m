// SPDX-License-Identifier: Apache-2.0
// The hash table of the concrete dictionary and set classes (Collections.h). A key goes to the
// bucket of its hash modulo the number of buckets, or the next free one after it, and the table
// grows by sizes of its own when it is full, so the keys come out in the order of their buckets,
// which is the order the oracle lists for dictionaries and sets
// (docs/spec/Foundation/NSDictionary.md, A2, A3, T3, T9; docs/spec/Foundation/NSSet.md, A2).
// The sizes, the making of a table again at another size, and the insertion and removal of an
// entry of a dictionary are CoreFoundation's, in ThirdParty/swift-corelibs-foundation
// (CFBasicHash.m); here are the search, the rules of the sets, and the copying and reading.
// The table neither retains nor releases: what it holds is the caller's. It keeps the hash of
// each key: a dictionary's table is made again without sending the keys a message, a set's table
// asks them again when it grows, as the oracle's sets do (docs/spec/Foundation/NSSet.md, N12).

#import <Foundation/NSRange.h>
#import "Collections.h"
#include <stdint.h>
#include <stdlib.h>

char _NashiTableRemovedMarker;

BOOL _NashiTableLive(id key) {
    return key != nil && key != NashiTableRemovedKey;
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
            if (stored == NashiTableRemovedKey) {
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

BOOL _NashiTableReserve(NashiTable *table, NSUInteger count) {
    NSUInteger index = _NashiHashTableIndexHolding(count);
    if (index == NSNotFound || index == 0) {
        return NO;
    }
    NashiTable reserved = {.size = index, .changes = table->changes + 1};
    NSUInteger buckets = _NashiTableBuckets(&reserved);
    id *keys = calloc(buckets, sizeof(id));
    void **values = calloc(buckets, sizeof(void *));
    NSUInteger *hashes = calloc(buckets, sizeof(NSUInteger));
    if (keys == NULL || values == NULL || hashes == NULL) {
        free(keys);
        free(values);
        free(hashes);
        return NO;
    }
    reserved.keys = keys;
    reserved.values = values;
    reserved.hashes = hashes;
    *table = reserved;
    return YES;
}

void _NashiTableCopyAtSize(NashiTable *copy, const NashiTable *table, NSUInteger index) {
    *copy = (NashiTable){.count = table->count};
    _NashiTableFill(copy, index, table);
}

void _NashiTableCopy(NashiTable *copy, const NashiTable *table) {
    _NashiTableCopyAtSize(copy, table, _NashiTableHolding(table->count));
}

// Sends `hash` to every key of the table, in the order of the buckets, and then to `key`, and
// makes the table again at the size `index` by the answers; NO, with the table as it was, when
// an answer changed it. `*keyHash` gets the answer of `key`.
static BOOL rehash(NashiTable *table, NSUInteger index, id key, NSUInteger *keyHash) {
    NSUInteger buckets = _NashiTableBuckets(table), changes = table->changes;
    NSUInteger *hashes = _NashiTableMemory(buckets, sizeof(NSUInteger));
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
    NSUInteger available = place->available, hash = place->hash, capacity = _NashiTableCapacity(table);
    BOOL grows = fillsBuckets ? table->count == _NashiTableBuckets(table) || table->count > capacity
                              : table->count + 1 > capacity;
    if (_NashiTableBuckets(table) == 0) {
        _NashiTableResize(table, _NashiTableHolding(1));
        available = NSNotFound;
    } else if (grows || available == NSNotFound) {
        if (!rehash(table, grows ? _NashiTableHolding(table->count + 1) : table->size, key, &hash)) {
            return NO;
        }
        available = NSNotFound;
    }
    _NashiTableStore(table, available, key, value, hash);
    return YES;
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
