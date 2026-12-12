// SPDX-License-Identifier: Apache-2.0
// What the Objective-C sources of Foundation share about the collection classes and the hash of
// a string, inside the library: none of it is a public declaration.

#ifndef NASHI_FOUNDATION_COLLECTIONS_H
#define NASHI_FOUNDATION_COLLECTIONS_H

#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>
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

// The description of `set` with `locale`, `level` levels in; autoreleased (NSDictionary.m).
__attribute__((visibility("hidden")))
NSString *_Nonnull _NashiDescriptionOfSet(NSSet *_Nonnull set, id _Nullable locale, NSUInteger level);

// Sets the value of a key of a dictionary that `NSMutableDictionary()` made: the entry of an equal
// key keeps its key, and any other key is retained, not copied (NSDictionary.m, for the codec of
// property lists, whose keys may be mutable strings).
__attribute__((visibility("hidden")))
void _NashiDictionarySetRetainingKey(NSMutableDictionary *_Nonnull dictionary, id _Nonnull key, id _Nonnull value);

// A new dictionary of the entries, of which the first of equal keys stays, each key retained, not
// copied; the caller owns it (NSDictionary.m, for the same).
__attribute__((visibility("hidden")))
NSDictionary *_Nonnull _NashiNewDictionaryRetainingKeys(const id _Nonnull *_Nullable keys, const id _Nonnull *_Nullable values,
                                                        NSUInteger count, BOOL isMutable);

// What the key-value coding of the root class answers to `valueForKey:` with `key`, sent to
// `object` as an instance of the root class (NSDictionary.m); the target has none yet.
__attribute__((visibility("hidden")))
id _Nullable _NashiRootValueForKey(id _Nonnull object, NSString *_Nonnull key);

// The smallest index of a table size (CFBasicHash.m in ThirdParty/swift-corelibs-foundation) whose
// table holds `count` entries, or NSNotFound when no table does.
__attribute__((visibility("hidden")))
NSUInteger _NashiHashTableIndexHolding(NSUInteger count);

// The hash table of the concrete dictionary and set classes (HashTable.m, and CFBasicHash.m in
// ThirdParty/swift-corelibs-foundation): per bucket a key, which is nil where no entry ever was or
// a marker where one was removed, and a word the owner gives its own meaning (the value of a
// dictionary, the counter of a counted set). The table neither retains nor releases what it holds.
// The zero structure is the table without buckets.
typedef struct {
    NSUInteger count;
    // Buckets that held an entry since removed: a search goes on past them.
    NSUInteger deleted;
    // The index of the table's size.
    NSUInteger size;
    // Goes up with every change of the entries or the buckets: what a search hands to code the
    // table does not own compares it before and after.
    NSUInteger changes;
    id _Nullable *_Nullable keys;
    void *_Nullable *_Nullable values;
    // The hash of each bucket's key, as the key last answered it to the table.
    NSUInteger *_Nullable hashes;
} NashiTable;

// Where a search left a key it did not find: its hash, the bucket an entry for it would go to
// (NSNotFound when the search met no free one), and the table's changes when it was searched.
typedef struct {
    NSUInteger hash;
    NSUInteger available;
    NSUInteger changes;
} NashiTablePlace;

// The marker of a bucket whose entry was removed: the address of a byte nothing reads.
__attribute__((visibility("hidden")))
extern char _NashiTableRemovedMarker;
#define NashiTableRemovedKey ((id)(void *)&_NashiTableRemovedMarker)

// Whether a bucket's key is an entry: neither nil nor the marker of a removed one.
__attribute__((visibility("hidden")))
BOOL _NashiTableLive(id _Nullable key);
__attribute__((visibility("hidden")))
NSUInteger _NashiTableBuckets(const NashiTable *_Nonnull table);
// The number of entries a table of the size of `table` holds before a dictionary's grows.
__attribute__((visibility("hidden")))
NSUInteger _NashiTableCapacity(const NashiTable *_Nonnull table);
// Zeroed memory for `count` items of `size` bytes, NULL for none; without memory the process ends.
__attribute__((visibility("hidden")))
void *_Nullable _NashiTableMemory(NSUInteger count, size_t size);
// The index of the smallest table that holds `count` entries; a count no table in memory can
// hold ends the process.
__attribute__((visibility("hidden")))
NSUInteger _NashiTableHolding(NSUInteger count);
// The bucket that holds a key equal to `key` (the stored key is sent isEqual:), or NSNotFound.
// `place` gets the key's hash and the bucket where an entry for the key would go: the first that
// was deleted on the way, or the empty one that ends the search, or NSNotFound when the search
// met neither. A table that the messages sent change is searched again.
__attribute__((visibility("hidden")))
NSUInteger _NashiTableFind(const NashiTable *_Nonnull table, id _Nonnull key, NashiTablePlace *_Nullable place);
// Gives `table` fresh buckets of the size `index`, which holds them, with the entries of `entries`
// in the order of their buckets, by the hashes kept there; the buckets `table` had are the caller's.
__attribute__((visibility("hidden")))
void _NashiTableFill(NashiTable *_Nonnull table, NSUInteger index, const NashiTable *_Nonnull entries);
// Moves the entries into a table of the size `index`, in the order of their buckets.
__attribute__((visibility("hidden")))
void _NashiTableResize(NashiTable *_Nonnull table, NSUInteger index);
// Gives `table`, which has no buckets, the empty buckets of the smallest size that holds `count`
// entries, and YES; NO, with the table left without buckets, when no size holds that many or the
// memory for them is not to be had.
__attribute__((visibility("hidden")))
BOOL _NashiTableReserve(NashiTable *_Nonnull table, NSUInteger count);
// Makes `copy`, a table without buckets, one of the smallest size that holds the entries of `table`, with them, in the
// order of their buckets, without sending them a message.
__attribute__((visibility("hidden")))
void _NashiTableCopy(NashiTable *_Nonnull copy, const NashiTable *_Nonnull table);
// _NashiTableCopy into buckets of the size `index`, which holds the entries of `table`.
__attribute__((visibility("hidden")))
void _NashiTableCopyAtSize(NashiTable *_Nonnull copy, const NashiTable *_Nonnull table, NSUInteger index);
// Puts an entry of the hash `hash` into the bucket `available`, which is free, or, when that is
// NSNotFound, into the first free one from the bucket of the hash on, which the table then has.
__attribute__((visibility("hidden")))
void _NashiTableStore(NashiTable *_Nonnull table, NSUInteger available, id _Nonnull key, void *_Nullable value, NSUInteger hash);
// Puts an entry whose key the search of `place` did not find into the table, and YES; NO and
// nothing when the table changed since that search, which the caller then makes again.
__attribute__((visibility("hidden")))
BOOL _NashiTableInsert(NashiTable *_Nonnull table, const NashiTablePlace *_Nonnull place, id _Nonnull key, void *_Nullable value);
// _NashiTableInsert as the oracle's sets grow (docs/spec/Foundation/NSSet.md, A2 table size,
// A2 construction orders and N12): the table grows, to the smallest size that holds one more,
// when `fillsBuckets` and it is full or holds more entries than its size's capacity, as sets and
// mutable sets do, or when not and one more is beyond that capacity, as counted sets do, and is made again by sending `hash` to every key it holds
// and to `key` once more (a table without buckets gets its first ones without a message); a table
// that an answer changed is left as it was, and NO. A table left with no bucket that was never
// used is not made again: a search for an absent key then meets every bucket, as the oracle's
// sets do (docs/spec/Foundation/NSSet.md, A2).
__attribute__((visibility("hidden")))
BOOL _NashiSetTableInsert(NashiTable *_Nonnull table, const NashiTablePlace *_Nonnull place, id _Nonnull key, void *_Nullable value, BOOL fillsBuckets);
// Takes the entry of a bucket out and leaves the buckets as they are, as the oracle's mutable sets
// do (docs/spec/Foundation/NSSet.md, A2 table size). The caller reads the entry first.
__attribute__((visibility("hidden")))
void _NashiSetTableRemove(NashiTable *_Nonnull table, NSUInteger bucket);
// Takes the entry of a bucket out; a table far larger than its entries need, or one with many
// deleted buckets, is made again. The caller reads the entry first.
__attribute__((visibility("hidden")))
void _NashiTableRemove(NashiTable *_Nonnull table, NSUInteger bucket);
// Leaves the table without buckets, then hands each entry it had to `release`.
__attribute__((visibility("hidden")))
void _NashiTableEmpty(NashiTable *_Nonnull table, void (*_Nonnull release)(id _Nonnull key, void *_Nullable value));
// Up to `length` keys and words from the bucket `*next` on, into either array that is given;
// `*next` moves past the buckets read. The number written.
__attribute__((visibility("hidden")))
NSUInteger _NashiTableRead(const NashiTable *_Nonnull table, NSUInteger *_Nonnull next, id _Nullable *_Nullable keys,
                           void *_Nullable *_Nullable values, NSUInteger length);

// The hash of a string, which `hash` of NSString answers, from its object or from `length` bytes of
// ASCII (CFStringHash.m in ThirdParty/swift-corelibs-foundation).
__attribute__((visibility("hidden")))
NSUInteger _NashiHashOfASCII(const uint8_t *_Nonnull bytes, NSUInteger length);
__attribute__((visibility("hidden")))
NSUInteger _NashiHashOfString(NSString *_Nonnull string);

#endif
