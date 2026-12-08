// SPDX-License-Identifier: Apache-2.0
// NSDictionary and NSMutableDictionary (https://developer.apple.com/documentation/foundation/nsdictionary,
// https://developer.apple.com/documentation/foundation/nsmutabledictionary), from the pages of
// their members and the answers of the oracle (docs/spec/Foundation/NSDictionary.md; the item
// names below are the memo's).
//
// Each class is the abstract head of a class cluster. Every member of the heads works through
// the primitive members, so a subclass that overrides those has the rest. Allocating either
// head itself gives an instance of its concrete class of this file, which keeps its entries in
// a hash table: a key goes to the bucket of its hash modulo the number of buckets, or the next
// free one after it, and the table grows by the sizes of NSArray.m when it is full. The keys
// come out in the order of their buckets, which is the order the oracle lists (A2, A3, T3, T9).
// When the table grows, shrinks or is made again is adapted from CoreFoundation's hash tables
// (swiftlang/swift-corelibs-foundation at swift-6.4.3-RELEASE,
// Sources/CoreFoundation/CFBasicHash.c, __CFBasicHashAddValue and __CFBasicHashRemoveValue).
//
// The answers the oracle gave where the pages say nothing: of keys that are equal, the first
// one given at creation stays, with its value (C1, C2); setting a value for a key that is there
// keeps the key and replaces the value (Y2); a copy of an immutable dictionary is the
// dictionary itself, any other copy and every mutable copy is a new dictionary that keeps the
// keys without copying them (Q4, Q5, Y1); the empty immutable dictionary is one object (C8); the
// hash is the count (Q3); an enumerator of a mutable dictionary walks its table as it is when
// each object is asked for (E7); the options of block enumeration change nothing (E2, E4).
//
// Where the pages say a member raises an exception (a nil key or value, arrays of different
// lengths, a key set not made by `sharedKeySetForKeys:`, a primitive member no subclass
// overrides), the member is unimplemented: there is no NSException yet.

#import <Foundation/NSDictionary.h>
#import <Foundation/NSEnumerator.h>
#import <Foundation/NSString.h>
#import "../Bridge/Collections.h"
#import "../Root/NashiUnimplemented.h"
#include <objc/message.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>

#pragma mark - The hash table

typedef struct {
    NSUInteger count;
    // Buckets that held an entry since removed: a search goes on past them.
    NSUInteger deleted;
    // The index of the table's size (_NashiHashTableBuckets).
    NSUInteger size;
    // Per bucket: nil where no entry ever was, Deleted, or the key.
    id *keys;
    id *values;
} Table;

static char deletedMarker;
#define Deleted ((id)(void *)&deletedMarker)

static BOOL live(id key) {
    return key != nil && key != Deleted;
}

static NSUInteger bucketsOf(const Table *table) {
    return _NashiHashTableBuckets(table->size);
}

// The index of the smallest table that holds `count` entries; a count no table in memory can
// hold ends the process.
static NSUInteger holding(NSUInteger count) {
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

// The bucket that holds a key equal to `key`, or NSNotFound. `available` gets the bucket where
// an entry for the key would go: the first that was deleted on the way, or the empty one that
// ends the search, or NSNotFound when the search met neither.
static NSUInteger find(const Table *table, id key, NSUInteger *available) {
    NSUInteger buckets = bucketsOf(table), free = NSNotFound;
    if (buckets > 0) {
        NSUInteger bucket = [key hash] % buckets;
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
            } else if (stored == key || [stored isEqual:key]) {
                if (available != NULL) {
                    *available = free;
                }
                return bucket;
            }
            bucket = bucket + 1 == buckets ? 0 : bucket + 1;
        }
    }
    if (available != NULL) {
        *available = free;
    }
    return NSNotFound;
}

// The first bucket without an entry from the bucket of `key` on; the table has one.
static NSUInteger emptyBucket(const Table *table, id key) {
    NSUInteger buckets = bucketsOf(table), bucket = [key hash] % buckets;
    while (live(table->keys[bucket])) {
        bucket = bucket + 1 == buckets ? 0 : bucket + 1;
    }
    return bucket;
}

// Moves the entries into a table of the size `index`, in the order of their buckets.
static void resize(Table *table, NSUInteger index) {
    NSUInteger oldBuckets = bucketsOf(table), buckets = _NashiHashTableBuckets(index);
    id *oldKeys = table->keys, *oldValues = table->values;
    table->keys = allocated(buckets, sizeof(id));
    table->values = allocated(buckets, sizeof(id));
    table->size = index;
    table->deleted = 0;
    for (NSUInteger old = 0; old < oldBuckets; old++) {
        if (live(oldKeys[old])) {
            NSUInteger bucket = emptyBucket(table, oldKeys[old]);
            table->keys[bucket] = oldKeys[old];
            table->values[bucket] = oldValues[old];
        }
    }
    free(oldKeys);
    free(oldValues);
}

// Puts an entry whose key is not in the table into it; the table takes both objects as they are
// (the caller has retained them). `available` is what `find` gave for the key.
static void insert(Table *table, NSUInteger available, id key, id value) {
    if (table->count + 1 > _NashiHashTableCapacity(table->size)) {
        resize(table, holding(table->count + 1));
        available = emptyBucket(table, key);
    } else if (available == NSNotFound) {
        resize(table, table->size);
        available = emptyBucket(table, key);
    } else if (table->keys[available] == Deleted) {
        table->deleted--;
    }
    table->keys[available] = key;
    table->values[available] = value;
    table->count++;
}

// Takes the entry of a bucket out; a table far larger than its entries need, or one with many
// deleted buckets, is made again.
static void removeBucket(Table *table, NSUInteger bucket) {
    id key = table->keys[bucket], value = table->values[bucket];
    table->keys[bucket] = Deleted;
    table->values[bucket] = nil;
    table->count--;
    table->deleted++;
    NSUInteger buckets = bucketsOf(table);
    if (table->size > 2 && table->count < _NashiHashTableCapacity(table->size - 2)) {
        resize(table, holding(table->count));
    } else if (buckets >= 20 && table->deleted >= buckets / 4) {
        resize(table, table->size);
    }
    [key release];
    [value release];
}

static void emptyTable(Table *table) {
    NSUInteger buckets = bucketsOf(table);
    id *keys = table->keys, *values = table->values;
    *table = (Table){0};
    for (NSUInteger bucket = 0; bucket < buckets; bucket++) {
        if (live(keys[bucket])) {
            [keys[bucket] release];
            [values[bucket] release];
        }
    }
    free(keys);
    free(values);
}

// Adds an entry unless an equal key is there (the first of equal keys stays); the key is copied
// or retained, the value retained.
static void addIfAbsent(Table *table, id key, id value, BOOL copyKey) {
    if (key == nil || value == nil) {
        NASHI_UNIMPLEMENTED("NSDictionary.init(objects:forKeys:count:)");
    }
    NSUInteger available;
    if (find(table, key, &available) == NSNotFound) {
        insert(table, available, copyKey ? [key copyWithZone:NULL] : [key retain], [value retain]);
    }
}

// Sets the value of a key: an equal key that is there stays and gets the value, any other key
// is copied in.
static void setEntry(Table *table, id key, id value) {
    NSUInteger available, bucket = find(table, key, &available);
    if (bucket != NSNotFound) {
        id old = table->values[bucket];
        table->values[bucket] = [value retain];
        [old release];
    } else {
        insert(table, available, [key copyWithZone:NULL], [value retain]);
    }
}

static id lookUp(const Table *table, id key) {
    if (key == nil) {
        return nil;
    }
    NSUInteger bucket = find(table, key, NULL);
    return bucket == NSNotFound ? nil : table->values[bucket];
}

// Up to `length` keys and values from the bucket `*next` on, into either array that is given;
// `*next` moves past the buckets read. The number written.
static NSUInteger readEntries(const Table *table, NSUInteger *next, id *keys, id *values, NSUInteger length) {
    NSUInteger buckets = bucketsOf(table), bucket = *next, written = 0;
    while (written < length && bucket < buckets) {
        if (live(table->keys[bucket])) {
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

static void enumerateTable(const Table *table, void (^block)(id key, id object, BOOL *stop)) {
    BOOL stop = NO;
    NSUInteger buckets = bucketsOf(table);
    for (NSUInteger bucket = 0; bucket < buckets && !stop; bucket++) {
        // The block may not change the dictionary (D20), but it may hold the entry no longer.
        id key = table->keys[bucket];
        if (live(key)) {
            id value = [[table->values[bucket] retain] autorelease];
            block([[key retain] autorelease], value, &stop);
        }
    }
}

// The keys and values of any dictionary, retained, in its order: what the copies and the
// initializers that take a dictionary are made of. The caller releases and frees them.
static NSUInteger entriesOf(NSDictionary *dictionary, id **keys, id **values) {
    NSUInteger count = [dictionary count];
    if (count > SIZE_MAX / sizeof(id) / 2) {
        abort();
    }
    *keys = allocated(count, sizeof(id));
    *values = allocated(count, sizeof(id));
    NSUInteger index = 0;
    for (id key in [dictionary keyEnumerator]) {
        if (index == count) {
            break;
        }
        (*keys)[index] = [key retain];
        (*values)[index] = [[dictionary objectForKey:key] retain];
        index++;
    }
    return index;
}

static void releaseEntries(id *keys, id *values, NSUInteger count) {
    for (NSUInteger index = 0; index < count; index++) {
        [keys[index] release];
        [values[index] release];
    }
    free(keys);
    free(values);
}

#pragma mark - The concrete classes

@interface _NashiDictionary : NSDictionary {
  @package
    Table _table;
}
@end

@interface _NashiMutableDictionary : NSMutableDictionary {
  @package
    Table _table;
    unsigned long _mutations;
}
@end

// The object `sharedKeySetForKeys:` answers: the keys it was given. A dictionary made with it is
// an ordinary mutable dictionary; the key set only says which keys are expected (D13).
@interface _NashiSharedKeySet : NSObject {
  @package
    NSArray *_keys;
}
@end

@implementation _NashiSharedKeySet

- (void)dealloc {
    [_keys release];
    [super dealloc];
}

@end

// The keys or the values of a concrete dictionary, read from its table when each is asked for.
@interface _NashiDictionaryEnumerator : NSEnumerator {
    id _dictionary;
    const Table *_table;
    NSUInteger _next;
    BOOL _values;
}
- (instancetype)initWithDictionary:(id)dictionary table:(const Table *)table values:(BOOL)values;
@end

@implementation _NashiDictionaryEnumerator

- (instancetype)initWithDictionary:(id)dictionary table:(const Table *)table values:(BOOL)values {
    self = [super init];
    _dictionary = [dictionary retain];
    _table = table;
    _values = values;
    return self;
}

// An exhausted enumerator lets its dictionary go and stays exhausted.
- (id)nextObject {
    if (_table == NULL) {
        return nil;
    }
    id key, value;
    if (readEntries(_table, &_next, &key, &value, 1) == 0) {
        _table = NULL;
        [_dictionary release];
        _dictionary = nil;
        return nil;
    }
    return _values ? value : key;
}

- (void)dealloc {
    [_dictionary release];
    [super dealloc];
}

@end

// The values of any dictionary, through its keys: each value is looked up when it is asked for.
@interface _NashiValueEnumerator : NSEnumerator {
    NSDictionary *_dictionary;
    NSEnumerator *_keys;
}
- (instancetype)initWithDictionary:(NSDictionary *)dictionary;
@end

@implementation _NashiValueEnumerator

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    self = [super init];
    _dictionary = [dictionary retain];
    _keys = [[dictionary keyEnumerator] retain];
    return self;
}

- (id)nextObject {
    id key = [_keys nextObject];
    if (key == nil) {
        [_keys release];
        _keys = nil;
        [_dictionary release];
        _dictionary = nil;
        return nil;
    }
    return [_dictionary objectForKey:key];
}

- (void)dealloc {
    [_keys release];
    [_dictionary release];
    [super dealloc];
}

@end

static pthread_once_t emptyOnce = PTHREAD_ONCE_INIT;
static _NashiDictionary *emptyDictionary;

static void makeEmptyDictionary(void) {
    emptyDictionary = (_NashiDictionary *)class_createInstance([_NashiDictionary class], 0);
}

// A new immutable dictionary of the entries, in their order: the keys are copied or retained.
static id newImmutable(id *keys, id *values, NSUInteger count, BOOL copyKeys) {
    if (count == 0) {
        pthread_once(&emptyOnce, makeEmptyDictionary);
        return [emptyDictionary retain];
    }
    _NashiDictionary *dictionary = (_NashiDictionary *)class_createInstance([_NashiDictionary class], 0);
    resize(&dictionary->_table, holding(count));
    for (NSUInteger index = 0; index < count; index++) {
        addIfAbsent(&dictionary->_table, keys[index], values[index], copyKeys);
    }
    return dictionary;
}

static id newMutable(id *keys, id *values, NSUInteger count) {
    _NashiMutableDictionary *dictionary = [[_NashiMutableDictionary alloc] initWithCapacity:count];
    for (NSUInteger index = 0; index < count; index++) {
        addIfAbsent(&dictionary->_table, keys[index], values[index], NO);
    }
    return dictionary;
}

@implementation _NashiDictionary

// The empty dictionary is one object, which the initializers answer in place of the receiver.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)init {
    [self release];
    pthread_once(&emptyOnce, makeEmptyDictionary);
    return [emptyDictionary retain];
}
#pragma clang diagnostic pop

- (instancetype)initWithObjects:(const id *)objects forKeys:(const id<NSCopying> *)keys count:(NSUInteger)cnt {
    if (cnt == 0) {
        [self release];
        pthread_once(&emptyOnce, makeEmptyDictionary);
        return [emptyDictionary retain];
    }
    self = [super init];
    resize(&_table, holding(cnt));
    for (NSUInteger index = 0; index < cnt; index++) {
        addIfAbsent(&_table, keys[index], objects[index], YES);
    }
    return self;
}

- (NSUInteger)count {
    return _table.count;
}

- (id)objectForKey:(id)aKey {
    return lookUp(&_table, aKey);
}

- (NSEnumerator *)keyEnumerator {
    return [[[_NashiDictionaryEnumerator alloc] initWithDictionary:self table:&_table values:NO] autorelease];
}

- (NSEnumerator *)objectEnumerator {
    return [[[_NashiDictionaryEnumerator alloc] initWithDictionary:self table:&_table values:YES] autorelease];
}

- (void)getObjects:(id *)objects andKeys:(id *)keys count:(NSUInteger)count {
    NSUInteger next = 0;
    readEntries(&_table, &next, keys, objects, count);
}

- (void)enumerateKeysAndObjectsWithOptions:(NSEnumerationOptions)opts usingBlock:(void (__attribute__((noescape)) ^)(id, id, BOOL *))block {
    enumerateTable(&_table, block);
}

// The receiver never changes, so the count of its mutations is a word that stays 0.
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    static unsigned long unchanged;
    NSUInteger next = state->state, written = readEntries(&_table, &next, buffer, NULL, length);
    state->state = next;
    state->itemsPtr = buffer;
    state->mutationsPtr = &unchanged;
    return written;
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

- (id)mutableCopyWithZone:(NSZone *)zone {
    NSUInteger count = _table.count, next = 0;
    id *keys = allocated(count, sizeof(id)), *values = allocated(count, sizeof(id));
    readEntries(&_table, &next, keys, values, count);
    id copy = newMutable(keys, values, count);
    free(keys);
    free(values);
    return copy;
}

- (void)dealloc {
    emptyTable(&_table);
    [super dealloc];
}

@end

@implementation _NashiMutableDictionary

- (instancetype)init {
    return [super init];
}

// The capacity is only where the table starts; the oracle's process ended for a negative one
// (C9), which is a count no table holds.
- (instancetype)initWithCapacity:(NSUInteger)numItems {
    NSUInteger index = _NashiHashTableIndexHolding(numItems);
    if (index == NSNotFound) {
        NASHI_UNIMPLEMENTED("NSMutableDictionary.init(capacity:)");
    }
    self = [super initWithCapacity:numItems];
    resize(&_table, index);
    return self;
}

- (instancetype)initWithObjects:(const id *)objects forKeys:(const id<NSCopying> *)keys count:(NSUInteger)cnt {
    self = [super initWithCapacity:cnt];
    if (cnt > 0) {
        resize(&_table, holding(cnt));
    }
    for (NSUInteger index = 0; index < cnt; index++) {
        addIfAbsent(&_table, keys[index], objects[index], YES);
    }
    return self;
}

- (NSUInteger)count {
    return _table.count;
}

- (id)objectForKey:(id)aKey {
    return lookUp(&_table, aKey);
}

- (NSEnumerator *)keyEnumerator {
    return [[[_NashiDictionaryEnumerator alloc] initWithDictionary:self table:&_table values:NO] autorelease];
}

- (NSEnumerator *)objectEnumerator {
    return [[[_NashiDictionaryEnumerator alloc] initWithDictionary:self table:&_table values:YES] autorelease];
}

- (void)getObjects:(id *)objects andKeys:(id *)keys count:(NSUInteger)count {
    NSUInteger next = 0;
    readEntries(&_table, &next, keys, objects, count);
}

- (void)enumerateKeysAndObjectsWithOptions:(NSEnumerationOptions)opts usingBlock:(void (__attribute__((noescape)) ^)(id, id, BOOL *))block {
    enumerateTable(&_table, block);
}

- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    NSUInteger next = state->state, written = readEntries(&_table, &next, buffer, NULL, length);
    state->state = next;
    state->itemsPtr = buffer;
    state->mutationsPtr = &_mutations;
    return written;
}

- (void)setObject:(id)anObject forKey:(id)aKey {
    if (anObject == nil || aKey == nil) {
        NASHI_UNIMPLEMENTED("NSMutableDictionary.setObject(_:forKey:)");
    }
    _mutations++;
    setEntry(&_table, aKey, anObject);
}

- (void)removeObjectForKey:(id)aKey {
    if (aKey == nil) {
        NASHI_UNIMPLEMENTED("NSMutableDictionary.removeObject(forKey:)");
    }
    NSUInteger bucket = find(&_table, aKey, NULL);
    if (bucket != NSNotFound) {
        _mutations++;
        removeBucket(&_table, bucket);
    }
}

- (void)removeAllObjects {
    _mutations++;
    emptyTable(&_table);
}

- (id)copyWithZone:(NSZone *)zone {
    NSUInteger count = _table.count, next = 0;
    id *keys = allocated(count, sizeof(id)), *values = allocated(count, sizeof(id));
    readEntries(&_table, &next, keys, values, count);
    id copy = newImmutable(keys, values, count, NO);
    free(keys);
    free(values);
    return copy;
}

- (id)mutableCopyWithZone:(NSZone *)zone {
    NSUInteger count = _table.count, next = 0;
    id *keys = allocated(count, sizeof(id)), *values = allocated(count, sizeof(id));
    readEntries(&_table, &next, keys, values, count);
    id copy = newMutable(keys, values, count);
    free(keys);
    free(values);
    return copy;
}

- (void)dealloc {
    emptyTable(&_table);
    [super dealloc];
}

@end

#pragma mark - Text

// The text of a description, built up in code units.
typedef struct {
    unichar *units;
    NSUInteger length, capacity;
} Text;

static void appendUnit(Text *text, unichar unit) {
    if (text->length == text->capacity) {
        text->capacity = text->capacity == 0 ? 64 : text->capacity * 2;
        if (text->capacity > SIZE_MAX / sizeof(unichar) || (text->units = realloc(text->units, text->capacity * sizeof(unichar))) == NULL) {
            abort();
        }
    }
    text->units[text->length++] = unit;
}

static void appendASCII(Text *text, const char *characters) {
    for (; *characters != '\0'; characters++) {
        appendUnit(text, (unichar)*characters);
    }
}

static void appendString(Text *text, NSString *string) {
    NSUInteger length = [string length];
    for (NSUInteger index = 0; index < length; index++) {
        appendUnit(text, [string characterAtIndex:index]);
    }
}

static void appendIndent(Text *text, NSUInteger level) {
    for (NSUInteger space = 0; space < 4 * level; space++) {
        appendUnit(text, ' ');
    }
}

static NSString *finished(Text *text) {
    NSString *string = [[NSString alloc] initWithCharacters:text->units length:text->length];
    free(text->units);
    return [string autorelease];
}

static BOOL plain(unichar unit) {
    return (unit >= 'a' && unit <= 'z') || (unit >= 'A' && unit <= 'Z') || (unit >= '0' && unit <= '9');
}

// A string as the property-list form writes it: as it is when it is not empty and every unit
// is a letter or digit of ASCII, and otherwise between quotation marks, with a
// backslash before a quotation mark or a backslash, the control characters of C by their
// escapes, and every other unit outside printable ASCII as \U and four lowercase hexadecimal
// digits (T2, T6).
static void appendQuoted(Text *text, NSString *string, BOOL always) {
    NSUInteger length = [string length];
    BOOL quoted = always || length == 0;
    for (NSUInteger index = 0; index < length && !quoted; index++) {
        quoted = !plain([string characterAtIndex:index]);
    }
    if (!quoted) {
        appendString(text, string);
        return;
    }
    static const char hex[] = "0123456789abcdef";
    appendUnit(text, '"');
    for (NSUInteger index = 0; index < length; index++) {
        unichar unit = [string characterAtIndex:index];
        switch (unit) {
        case '"': appendASCII(text, "\\\""); break;
        case '\\': appendASCII(text, "\\\\"); break;
        case '\a': appendASCII(text, "\\a"); break;
        case '\b': appendASCII(text, "\\b"); break;
        case '\f': appendASCII(text, "\\f"); break;
        case '\n': appendASCII(text, "\\n"); break;
        case '\r': appendASCII(text, "\\r"); break;
        case '\t': appendASCII(text, "\\t"); break;
        case '\v': appendASCII(text, "\\v"); break;
        default:
            if (unit >= 0x20 && unit < 0x7f) {
                appendUnit(text, unit);
            } else {
                appendASCII(text, "\\U");
                for (int shift = 12; shift >= 0; shift -= 4) {
                    appendUnit(text, (unichar)hex[(unit >> shift) & 0xf]);
                }
            }
        }
    }
    appendUnit(text, '"');
}

// A key, value or element of a description: a string quoted as needed; an array or a dictionary
// by its description with the locale, one level in; anything else by its `description`, quoted
// as needed, even when it answers `descriptionWithLocale:indent:` (docs/spec/Foundation/NSArray.md,
// D50, as the oracle answered T8). The oracle's number gave the same text with every
// locale (T5), so the locale goes only to the collections.
static void appendElement(Text *text, id object, id locale, NSUInteger level) {
    if ([object isKindOfClass:[NSString class]]) {
        appendQuoted(text, object, NO);
    } else if ([object isKindOfClass:[NSArray class]] || [object isKindOfClass:[NSDictionary class]]) {
        appendString(text, [object descriptionWithLocale:locale indent:level]);
    } else {
        appendQuoted(text, [object description], NO);
    }
}

// The description of an array (docs/spec/Foundation/NSArray.md, D49, D50): its elements in
// order, one to a line, separated by commas, in parentheses, with the indent of a dictionary's
// description and the same limit of 100 levels (the oracle's answers to T3, T4, T6 and T7).
NSString *_NashiDescriptionOfArray(NSArray *array, id locale, NSUInteger level) {
    if (level > 100) {
        level = 100;
    }
    NSUInteger count = [array count];
    Text text = {0};
    appendIndent(&text, level);
    appendASCII(&text, "(\n");
    for (NSUInteger index = 0; index < count; index++) {
        appendIndent(&text, level + 1);
        appendElement(&text, [array objectAtIndex:index], locale, level + 1);
        appendASCII(&text, index + 1 < count ? ",\n" : "\n");
    }
    appendIndent(&text, level);
    appendUnit(&text, ')');
    return finished(&text);
}

static NSInteger compareUnits(NSString *one, NSString *other);

#pragma mark - NSDictionary

@implementation NSDictionary

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSDictionary class]) {
        return [_NashiDictionary allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

- (instancetype)init {
    return [super init];
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)initWithObjects:(const id *)objects forKeys:(const id<NSCopying> *)keys count:(NSUInteger)cnt {
    NASHI_UNIMPLEMENTED("NSDictionary.init(objects:forKeys:count:)");
}
#pragma clang diagnostic pop

- (NSUInteger)count {
    NASHI_UNIMPLEMENTED("NSDictionary.count");
}

- (id)objectForKey:(id)aKey {
    NASHI_UNIMPLEMENTED("NSDictionary.object(forKey:)");
}

- (NSEnumerator *)keyEnumerator {
    NASHI_UNIMPLEMENTED("NSDictionary.keyEnumerator()");
}

#pragma mark Creating

- (instancetype)initWithObjects:(NSArray *)objects forKeys:(NSArray *)keys {
    NSUInteger count = [objects count];
    if ([keys count] != count) {
        NASHI_UNIMPLEMENTED("NSDictionary.init(objects:forKeys:)");
    }
    id *objectArray = allocated(count, sizeof(id)), *keyArray = allocated(count, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        objectArray[index] = [objects objectAtIndex:index];
        keyArray[index] = [keys objectAtIndex:index];
    }
    self = [self initWithObjects:objectArray forKeys:keyArray count:count];
    free(objectArray);
    free(keyArray);
    return self;
}

- (instancetype)initWithObject:(id)object forKey:(id<NSCopying>)key {
    if (object == nil || key == nil) {
        NASHI_UNIMPLEMENTED("NSDictionary.init(object:forKey:)");
    }
    return [self initWithObjects:&object forKeys:&key count:1];
}

- (instancetype)initWithDictionary:(NSDictionary *)otherDictionary {
    return [self initWithDictionary:otherDictionary copyItems:NO];
}

// With `flag` each value is replaced by its copy (D11).
- (instancetype)initWithDictionary:(NSDictionary *)otherDictionary copyItems:(BOOL)flag {
    id *keys, *values;
    NSUInteger count = entriesOf(otherDictionary, &keys, &values);
    if (flag) {
        for (NSUInteger index = 0; index < count; index++) {
            id copy = [values[index] copyWithZone:NULL];
            [values[index] release];
            values[index] = copy;
        }
    }
    self = [self initWithObjects:values forKeys:keys count:count];
    releaseEntries(keys, values, count);
    return self;
}

+ (id)sharedKeySetForKeys:(NSArray *)keys {
    _NashiSharedKeySet *set = [[_NashiSharedKeySet alloc] init];
    set->_keys = [keys copyWithZone:NULL];
    return [set autorelease];
}

#pragma mark Copying

- (id)copyWithZone:(NSZone *)zone {
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values);
    id copy = newImmutable(keys, values, count, NO);
    releaseEntries(keys, values, count);
    return copy;
}

- (id)mutableCopyWithZone:(NSZone *)zone {
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values);
    id copy = newMutable(keys, values, count);
    releaseEntries(keys, values, count);
    return copy;
}

#pragma mark Looking up

- (NSArray *)allKeys {
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values);
    NSArray *array = _NashiNewArray(keys, count);
    releaseEntries(keys, values, count);
    return [array autorelease];
}

- (NSArray *)allValues {
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values);
    NSArray *array = _NashiNewArray(values, count);
    releaseEntries(keys, values, count);
    return [array autorelease];
}

- (NSArray *)allKeysForObject:(id)anObject {
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values), found = 0;
    id *matching = allocated(count, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        if (values[index] == anObject || [values[index] isEqual:anObject]) {
            matching[found++] = keys[index];
        }
    }
    NSArray *array = _NashiNewArray(matching, found);
    free(matching);
    releaseEntries(keys, values, count);
    return [array autorelease];
}

// D16: a key that starts with "@" is the key of the rest for the key-value coding of the root
// class, which the target does not have yet.
- (id)valueForKey:(NSString *)key {
    NSUInteger length = [key length];
    if (length > 0 && [key characterAtIndex:0] == '@') {
        Class root = class_getSuperclass([NSDictionary class]);
        if (!class_respondsToSelector(root, @selector(valueForKey:))) {
            NASHI_UNIMPLEMENTED("NSObject.value(forKey:)");
        }
        unichar *units = allocated(length - 1, sizeof(unichar));
        [key getCharacters:units range:(NSRange){1, length - 1}];
        NSString *rest = [[NSString alloc] initWithCharacters:units length:length - 1];
        free(units);
        struct objc_super parent = {self, root};
        id value = ((id (*)(struct objc_super *, SEL, id))(void *)objc_msgSendSuper)(&parent, @selector(valueForKey:), rest);
        [rest release];
        return value;
    }
    return [self objectForKey:key];
}

- (NSArray *)objectsForKeys:(NSArray *)keys notFoundMarker:(id)marker {
    NSUInteger count = [keys count];
    id *objects = allocated(count, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        id object = [self objectForKey:[keys objectAtIndex:index]];
        objects[index] = object != nil ? object : marker;
    }
    NSArray *array = _NashiNewArray(objects, count);
    free(objects);
    return [array autorelease];
}

- (id)objectForKeyedSubscript:(id)key {
    return [self objectForKey:key];
}

- (NSEnumerator *)objectEnumerator {
    return [[[_NashiValueEnumerator alloc] initWithDictionary:self] autorelease];
}

// The standard library asks a dictionary that is not its own for its keys this way
// (stdlib/public/core/DictionaryBridging.swift of the Swift project); either array may be NULL.
- (void)getObjects:(id *)objects andKeys:(id *)keys count:(NSUInteger)count {
    NSUInteger index = 0;
    for (id key in [self keyEnumerator]) {
        if (index == count) {
            break;
        }
        if (keys != NULL) {
            keys[index] = key;
        }
        if (objects != NULL) {
            objects[index] = [self objectForKey:key];
        }
        index++;
    }
}

#pragma mark Enumerating

- (void)enumerateKeysAndObjectsUsingBlock:(void (__attribute__((noescape)) ^)(id, id, BOOL *))block {
    [self enumerateKeysAndObjectsWithOptions:0 usingBlock:block];
}

- (void)enumerateKeysAndObjectsWithOptions:(NSEnumerationOptions)opts usingBlock:(void (__attribute__((noescape)) ^)(id, id, BOOL *))block {
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values);
    BOOL stop = NO;
    for (NSUInteger index = 0; index < count && !stop; index++) {
        block(keys[index], values[index], &stop);
    }
    releaseEntries(keys, values, count);
}

// Through the key enumerator, which a subclass overrides: the keys before `state->state` are
// passed over again at each call, since the state cannot hold the enumerator.
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    NSEnumerator *keys = [self keyEnumerator];
    for (NSUInteger skipped = 0; skipped < state->state; skipped++) {
        if ([keys nextObject] == nil) {
            return 0;
        }
    }
    NSUInteger written = 0;
    id key;
    while (written < length && (key = [keys nextObject]) != nil) {
        buffer[written++] = key;
    }
    state->state += written;
    state->itemsPtr = buffer;
    state->mutationsPtr = &state->extra[0];
    return written;
}

#pragma mark Sorting

// The keys in the order of their values under `comparator`, sent to one value with the other as
// its argument; a merge sort, which keeps values that compare the same in the order of the keys.
- (NSArray *)keysSortedByValueUsingSelector:(SEL)comparator {
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values);
    NSUInteger *order = allocated(count, sizeof(NSUInteger)), *spare = allocated(count, sizeof(NSUInteger));
    for (NSUInteger index = 0; index < count; index++) {
        order[index] = index;
    }
    NSInteger (*send)(id, SEL, id) = (NSInteger (*)(id, SEL, id))(void *)objc_msgSend;
    for (NSUInteger width = 1; width < count; width *= 2) {
        for (NSUInteger start = 0; start < count; start += 2 * width) {
            NSUInteger middle = start + width < count ? start + width : count;
            NSUInteger end = middle + width < count ? middle + width : count;
            NSUInteger left = start, right = middle, out = start;
            while (left < middle && right < end) {
                if (send(values[order[right]], comparator, values[order[left]]) < 0) {
                    spare[out++] = order[right++];
                } else {
                    spare[out++] = order[left++];
                }
            }
            while (left < middle) {
                spare[out++] = order[left++];
            }
            while (right < end) {
                spare[out++] = order[right++];
            }
        }
        NSUInteger *swap = order;
        order = spare;
        spare = swap;
    }
    id *sorted = allocated(count, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        sorted[index] = keys[order[index]];
    }
    NSArray *array = _NashiNewArray(sorted, count);
    free(sorted);
    free(order);
    free(spare);
    releaseEntries(keys, values, count);
    return [array autorelease];
}

#pragma mark Comparing

// D34: the same number of entries, and for each key the two values are equal.
- (BOOL)isEqualToDictionary:(NSDictionary *)otherDictionary {
    if (otherDictionary == self) {
        return YES;
    }
    if (otherDictionary == nil || [otherDictionary count] != [self count]) {
        return NO;
    }
    for (id key in [self keyEnumerator]) {
        id mine = [self objectForKey:key], other = [otherDictionary objectForKey:key];
        if (other == nil || (mine != other && ![mine isEqual:other])) {
            return NO;
        }
    }
    return YES;
}

- (BOOL)isEqual:(id)object {
    if (object == self) {
        return YES;
    }
    return [object isKindOfClass:[NSDictionary class]] && [self isEqualToDictionary:object];
}

- (NSUInteger)hash {
    return [self count];
}

#pragma mark Describing

- (NSString *)description {
    return [self descriptionWithLocale:nil indent:0];
}

- (NSString *)descriptionWithLocale:(id)locale {
    return [self descriptionWithLocale:locale indent:0];
}

// D36, D37: four spaces of indent per level, at most 100 levels (T4); the entries in the order
// of their keys when every key is a string, and otherwise in the dictionary's order (T3, T9).
- (NSString *)descriptionWithLocale:(id)locale indent:(NSUInteger)level {
    if (level > 100) {
        level = 100;
    }
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values);
    BOOL strings = YES;
    for (NSUInteger index = 0; index < count && strings; index++) {
        strings = [keys[index] isKindOfClass:[NSString class]];
    }
    if (strings) {
        // An insertion sort: the keys are distinct, so no two compare the same.
        for (NSUInteger index = 1; index < count; index++) {
            id key = keys[index], value = values[index];
            NSUInteger place = index;
            while (place > 0 && compareUnits(keys[place - 1], key) > 0) {
                keys[place] = keys[place - 1];
                values[place] = values[place - 1];
                place--;
            }
            keys[place] = key;
            values[place] = value;
        }
    }
    Text text = {0};
    appendIndent(&text, level);
    appendASCII(&text, "{\n");
    for (NSUInteger index = 0; index < count; index++) {
        appendIndent(&text, level + 1);
        appendElement(&text, keys[index], locale, level + 1);
        appendASCII(&text, " = ");
        appendElement(&text, values[index], locale, level + 1);
        appendASCII(&text, ";\n");
    }
    appendIndent(&text, level);
    appendUnit(&text, '}');
    releaseEntries(keys, values, count);
    return finished(&text);
}

// D38: one line `"key" = value;` per entry in the dictionary's order, the key always quoted, a
// string value always quoted, any other value by its description, quoted as needed (T6).
- (NSString *)descriptionInStringsFileFormat {
    id *keys, *values;
    NSUInteger count = entriesOf(self, &keys, &values);
    Text text = {0};
    for (NSUInteger index = 0; index < count; index++) {
        id key = keys[index], value = values[index];
        appendQuoted(&text, [key isKindOfClass:[NSString class]] ? key : [key description], YES);
        appendASCII(&text, " = ");
        if ([value isKindOfClass:[NSString class]]) {
            appendQuoted(&text, value, YES);
        } else {
            appendQuoted(&text, [value description], NO);
        }
        appendASCII(&text, ";\n");
    }
    releaseEntries(keys, values, count);
    return finished(&text);
}

@end

// The order of two strings by their code units, one by one.
static NSInteger compareUnits(NSString *one, NSString *other) {
    NSUInteger oneLength = [one length], otherLength = [other length];
    NSUInteger shared = oneLength < otherLength ? oneLength : otherLength;
    for (NSUInteger index = 0; index < shared; index++) {
        unichar mine = [one characterAtIndex:index], theirs = [other characterAtIndex:index];
        if (mine != theirs) {
            return mine < theirs ? -1 : 1;
        }
    }
    return oneLength == otherLength ? 0 : (oneLength < otherLength ? -1 : 1);
}

#pragma mark - NSMutableDictionary

@implementation NSMutableDictionary

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSMutableDictionary class]) {
        return [_NashiMutableDictionary allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

- (instancetype)init {
    return [super init];
}

- (instancetype)initWithCapacity:(NSUInteger)numItems {
    return [super init];
}

// Unlike the other two, this designated initializer of a subclass that does not override it
// puts its entries in with the primitive member.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)initWithObjects:(const id *)objects forKeys:(const id<NSCopying> *)keys count:(NSUInteger)cnt {
    self = [self initWithCapacity:cnt];
    for (NSUInteger index = 0; index < cnt; index++) {
        if (objects[index] == nil || keys[index] == nil) {
            NASHI_UNIMPLEMENTED("NSDictionary.init(objects:forKeys:count:)");
        }
        if ([self objectForKey:keys[index]] == nil) {
            [self setObject:objects[index] forKey:keys[index]];
        }
    }
    return self;
}
#pragma clang diagnostic pop

// D13: a mutable dictionary like any other; an object that is no key set raises.
- (instancetype)initWithSharedKeySet:(id)keyset {
    if (![keyset isKindOfClass:[_NashiSharedKeySet class]]) {
        NASHI_UNIMPLEMENTED("NSMutableDictionary.init(sharedKeySet:)");
    }
    return [self initWithCapacity:[((_NashiSharedKeySet *)keyset)->_keys count]];
}

- (void)setObject:(id)anObject forKey:(id)aKey {
    NASHI_UNIMPLEMENTED("NSMutableDictionary.setObject(_:forKey:)");
}

- (void)removeObjectForKey:(id)aKey {
    NASHI_UNIMPLEMENTED("NSMutableDictionary.removeObject(forKey:)");
}

// D29: nil removes the entry; any key, "@" first or not, is a key of the dictionary (M2).
- (void)setValue:(id)value forKey:(NSString *)key {
    if (value == nil) {
        [self removeObjectForKey:key];
    } else {
        [self setObject:value forKey:key];
    }
}

- (void)setObject:(id)obj forKeyedSubscript:(id<NSCopying>)key {
    if (obj == nil) {
        [self removeObjectForKey:key];
    } else {
        [self setObject:obj forKey:key];
    }
}

// The entries of the other dictionary are read first, so that the receiver may be the other.
- (void)addEntriesFromDictionary:(NSDictionary *)otherDictionary {
    id *keys, *values;
    NSUInteger count = entriesOf(otherDictionary, &keys, &values);
    for (NSUInteger index = 0; index < count; index++) {
        [self setObject:values[index] forKey:keys[index]];
    }
    releaseEntries(keys, values, count);
}

- (void)setDictionary:(NSDictionary *)otherDictionary {
    id *keys, *values;
    NSUInteger count = entriesOf(otherDictionary, &keys, &values);
    [self removeAllObjects];
    for (NSUInteger index = 0; index < count; index++) {
        [self setObject:values[index] forKey:keys[index]];
    }
    releaseEntries(keys, values, count);
}

- (void)removeAllObjects {
    [self removeObjectsForKeys:[self allKeys]];
}

- (void)removeObjectsForKeys:(NSArray *)keyArray {
    NSUInteger count = [keyArray count];
    for (NSUInteger index = 0; index < count; index++) {
        [self removeObjectForKey:[keyArray objectAtIndex:index]];
    }
}

@end
