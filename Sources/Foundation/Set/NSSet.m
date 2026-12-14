// SPDX-License-Identifier: Apache-2.0
// NSSet, NSMutableSet and NSCountedSet (https://developer.apple.com/documentation/foundation/nsset,
// https://developer.apple.com/documentation/foundation/nsmutableset,
// https://developer.apple.com/documentation/foundation/nscountedset), from the pages of their
// members and the answers of the oracle (docs/spec/Foundation/NSSet.md; the item names below are
// the memo's).
//
// NSSet and NSMutableSet are the abstract heads of a class cluster. Every member of the heads
// works through the primitive members, so a subclass that overrides those has the rest.
// Allocating either head itself gives an instance of a concrete class of this file, which keeps
// its members in the hash table of Sources/Foundation/Bridge/HashTable.m, so they come out in the
// order of its buckets (A2). NSCountedSet keeps its counters in the words of the same table.
//
// The answers the oracle gave where the pages say nothing: of equal objects the first given
// stays (C3, M1, M2); the empty immutable set is one object (C10); an immutable set of one member
// compares an object with it directly, sending isEqual: to the object and asking no hash (L4);
// removing an absent object does nothing (M3); the hash is the number of distinct members (Q4);
// equality and inclusion read the counters of a counted set (Q3, Q8); `intersect` leaves a
// counted object as often as the other set holds it, and `minus` takes one instance (M8); a copy
// of an immutable set is the set itself, of a mutable set an immutable set, and either copy of a
// counted set is a counted set with the counters (Q5 to Q7); a member that answers nil to
// `valueForKey:` adds nothing to the result, which is an immutable set (V1, V2); the options of
// block enumeration change nothing (E3, E8).
//
// Where the pages say a member raises an exception (a nil member, a primitive member no subclass
// overrides), the member is unimplemented: there is no NSException yet.

#import <Foundation/NSEnumerator.h>
#import <Foundation/NSRange.h>
#import <Foundation/NSSet.h>
#import "../Bridge/Collections.h"
#import "../Root/NashiUnimplemented.h"
#include <objc/runtime.h>
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>

#pragma mark - Members

static void *allocated(NSUInteger count, size_t size) {
    if (count == 0) {
        return NULL;
    }
    if (count > SIZE_MAX / size) {
        abort();
    }
    void *memory = calloc(count, size);
    if (memory == NULL) {
        abort();
    }
    return memory;
}

// The members of any set, retained, in its order. The caller releases and frees them.
static NSUInteger membersOf(NSSet *set, id **members) {
    NSUInteger count = [set count];
    *members = allocated(count, sizeof(id));
    NSUInteger index = 0;
    for (id member in [set objectEnumerator]) {
        if (index == count) {
            break;
        }
        (*members)[index++] = [member retain];
    }
    return index;
}

static void releaseMembers(id *members, NSUInteger count) {
    for (NSUInteger index = 0; index < count; index++) {
        [members[index] release];
    }
    free(members);
}

// How many times a set holds an object: its counter in a counted set, otherwise 1 for a member.
static NSUInteger occurrences(NSSet *set, id object) {
    if ([set isKindOfClass:[NSCountedSet class]]) {
        return [(NSCountedSet *)set countForObject:object];
    }
    return [set member:object] != nil ? 1 : 0;
}

// The objects of an array, not retained, in a buffer the caller frees.
static id *objectsOf(NSArray *array, NSUInteger *count) {
    *count = [array count];
    id *objects = allocated(*count, sizeof(id));
    for (NSUInteger index = 0; index < *count; index++) {
        objects[index] = [array objectAtIndex:index];
    }
    return objects;
}

#pragma mark - The table

static void releaseKey(id key, void *value) {
    [key release];
}

static NSUInteger counterAt(const NashiTable *table, NSUInteger bucket) {
    return (NSUInteger)(uintptr_t)table->values[bucket];
}

// Adds the object with its counter unless an equal one is a member; whether it was added.
// The table is searched again when retaining the object changed it.
static BOOL insertAbsent(NashiTable *table, id object, NSUInteger count, BOOL fillsBuckets) {
    for (;;) {
        NashiTablePlace place;
        if (_NashiTableFind(table, object, &place) != NSNotFound) {
            return NO;
        }
        [object retain];
        if (_NashiSetTableInsert(table, &place, object, (void *)(uintptr_t)count, fillsBuckets)) {
            return YES;
        }
        [object release];
    }
}

// Adds the object unless an equal one is a member (the first stays); whether it was added.
static BOOL addMember(NashiTable *table, id object, const char *api) {
    if (object == nil) {
        NASHI_UNIMPLEMENTED(api);
    }
    return insertAbsent(table, object, 1, YES);
}

// Raises the counter of an equal member, or adds the object with the counter 1, searching again
// when retaining the object changed the table. The table grows as a counted set's does (A2
// construction orders, N13).
static void addCounted(NashiTable *table, id object, const char *api) {
    if (object == nil) {
        NASHI_UNIMPLEMENTED(api);
    }
    for (;;) {
        NashiTablePlace place;
        NSUInteger bucket = _NashiTableFind(table, object, &place);
        if (bucket != NSNotFound) {
            table->values[bucket] = (void *)(uintptr_t)(counterAt(table, bucket) + 1);
            return;
        }
        [object retain];
        if (_NashiSetTableInsert(table, &place, object, (void *)(uintptr_t)1, NO)) {
            return;
        }
        [object release];
    }
}

// Takes the member of a bucket out and lets it go once the table is whole again.
static void removeBucket(NashiTable *table, NSUInteger bucket) {
    id member = table->keys[bucket];
    _NashiSetTableRemove(table, bucket);
    [member release];
}

// The same for a counted set, whose table shrinks as members go, as the oracle's order shows
// (A2 construction orders: `a2_counted_added*_removed_to*_order`).
static void removeCountedBucket(NashiTable *table, NSUInteger bucket) {
    id member = table->keys[bucket];
    _NashiTableRemove(table, bucket);
    [member release];
}

// Retains every key of a table that was copied from another.
static void retainKeys(const NashiTable *table) {
    NSUInteger next = 0;
    id key;
    while (_NashiTableRead(table, &next, &key, NULL, 1) == 1) {
        [key retain];
    }
}

static id lookUp(const NashiTable *table, id object) {
    if (object == nil) {
        return nil;
    }
    NSUInteger bucket = _NashiTableFind(table, object, NULL);
    return bucket == NSNotFound ? nil : table->keys[bucket];
}

// Fast enumeration of a table: as many members as the buffer takes, from the bucket the state
// holds.
static NSUInteger enumerateTable(const NashiTable *table, unsigned long *mutations, NSFastEnumerationState *state, id *buffer, NSUInteger length) {
    NSUInteger next = state->state, written = _NashiTableRead(table, &next, buffer, NULL, length);
    state->state = next;
    state->itemsPtr = buffer;
    state->mutationsPtr = mutations;
    return written;
}

#pragma mark - Enumerators

// The members of a concrete set, read from its table when each is asked for.
@interface _NashiSetEnumerator : NSEnumerator {
    id _set;
    const NashiTable *_table;
    NSUInteger _next;
}
- (instancetype)initWithSet:(id)set table:(const NashiTable *)table;
@end

@implementation _NashiSetEnumerator

- (instancetype)initWithSet:(id)set table:(const NashiTable *)table {
    self = [super init];
    _set = [set retain];
    _table = table;
    return self;
}

// An exhausted enumerator lets its set go and stays exhausted (D23).
- (id)nextObject {
    if (_table == NULL) {
        return nil;
    }
    id member;
    if (_NashiTableRead(_table, &_next, &member, NULL, 1) == 0) {
        _table = NULL;
        [_set release];
        _set = nil;
        return nil;
    }
    return member;
}

- (void)dealloc {
    [_set release];
    [super dealloc];
}

@end

// The one member of a set of one.
@interface _NashiOneObjectEnumerator : NSEnumerator {
    id _object;
}
- (instancetype)initWithObject:(id)object;
@end

@implementation _NashiOneObjectEnumerator

- (instancetype)initWithObject:(id)object {
    self = [super init];
    _object = [object retain];
    return self;
}

- (id)nextObject {
    id object = [_object autorelease];
    _object = nil;
    return object;
}

- (void)dealloc {
    [_object release];
    [super dealloc];
}

@end

#pragma mark - The immutable classes

@interface _NashiSet : NSSet {
  @package
    NashiTable _table;
}
@end

@interface _NashiSingleObjectSet : NSSet {
  @package
    id _object;
}
@end

@interface _NashiMutableSet : NSMutableSet {
  @package
    NashiTable _table;
    unsigned long _mutations;
}
@end

@interface NSCountedSet () {
  @package
    NashiTable _table;
    unsigned long _mutations;
}
@end

static pthread_once_t emptyOnce = PTHREAD_ONCE_INIT;
static _NashiSet *emptySet;

static void makeEmptySet(void) {
    emptySet = (_NashiSet *)class_createInstance([_NashiSet class], 0);
}

// A new immutable set of the distinct objects, the first of equal ones: the empty set, a set of
// one, or a set with a table.
static id newImmutable(const id *objects, NSUInteger count) {
    NashiTable table = {0};
    if (count > 0) {
        _NashiTableResize(&table, _NashiTableHolding(count));
    }
    for (NSUInteger index = 0; index < count; index++) {
        addMember(&table, objects[index], "NSSet.init(objects:count:)");
    }
    if (table.count == 0) {
        _NashiTableEmpty(&table, releaseKey);
        pthread_once(&emptyOnce, makeEmptySet);
        return [emptySet retain];
    }
    if (table.count == 1) {
        _NashiSingleObjectSet *set = (_NashiSingleObjectSet *)class_createInstance([_NashiSingleObjectSet class], 0);
        NSUInteger next = 0;
        _NashiTableRead(&table, &next, &set->_object, NULL, 1);
        [set->_object retain];
        _NashiTableEmpty(&table, releaseKey);
        return set;
    }
    _NashiSet *set = (_NashiSet *)class_createInstance([_NashiSet class], 0);
    set->_table = table;
    return set;
}

static id newMutable(const id *objects, NSUInteger count) {
    _NashiMutableSet *set = [[_NashiMutableSet alloc] initWithCapacity:count];
    for (NSUInteger index = 0; index < count; index++) {
        addMember(&set->_table, objects[index], "NSSet.init(objects:count:)");
    }
    return set;
}

// A new immutable set of the members of a set, as they are now.
static id immutableCopy(NSSet *set) {
    id *members;
    NSUInteger count = membersOf(set, &members);
    id copy = newImmutable(members, count);
    releaseMembers(members, count);
    return copy;
}

// A new immutable set of the members of a table, in buckets of its size.
static id immutableCopyAtSize(const NashiTable *table) {
    _NashiSet *copy = (_NashiSet *)class_createInstance([_NashiSet class], 0);
    _NashiTableCopyAtSize(&copy->_table, table, table->size);
    retainKeys(&copy->_table);
    return copy;
}

static id mutableCopy(NSSet *set) {
    id *members;
    NSUInteger count = membersOf(set, &members);
    id copy = newMutable(members, count);
    releaseMembers(members, count);
    return copy;
}

@implementation _NashiSet

// The empty set is one object, which the initializers answer in place of the receiver; any other
// set is made by newImmutable, which picks the class by the number of distinct members.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)init {
    [self release];
    pthread_once(&emptyOnce, makeEmptySet);
    return [emptySet retain];
}

- (instancetype)initWithObjects:(const id *)objects count:(NSUInteger)cnt {
    [self release];
    return newImmutable(objects, cnt);
}
#pragma clang diagnostic pop

- (NSUInteger)count {
    return _table.count;
}

- (id)member:(id)object {
    return lookUp(&_table, object);
}

- (NSEnumerator *)objectEnumerator {
    return [[[_NashiSetEnumerator alloc] initWithSet:self table:&_table] autorelease];
}

// The receiver never changes, so the count of its mutations is a word that stays 0.
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    static unsigned long unchanged;
    return enumerateTable(&_table, &unchanged, state, buffer, length);
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

- (void)dealloc {
    _NashiTableEmpty(&_table, releaseKey);
    [super dealloc];
}

@end

@implementation _NashiSingleObjectSet

- (NSUInteger)count {
    return 1;
}

- (id)member:(id)object {
    if (object == nil) {
        return nil;
    }
    return object == _object || [object isEqual:_object] ? _object : nil;
}

- (NSEnumerator *)objectEnumerator {
    return [[[_NashiOneObjectEnumerator alloc] initWithObject:_object] autorelease];
}

- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    static unsigned long unchanged;
    state->itemsPtr = &_object;
    state->mutationsPtr = &unchanged;
    if (state->state != 0) {
        return 0;
    }
    state->state = 1;
    return 1;
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

- (void)dealloc {
    [_object release];
    [super dealloc];
}

@end

#pragma mark - NSSet

@implementation NSSet

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSSet class]) {
        return [_NashiSet allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

- (instancetype)init {
    return [super init];
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)initWithObjects:(const id *)objects count:(NSUInteger)cnt {
    NASHI_UNIMPLEMENTED("NSSet.init(objects:count:)");
}
#pragma clang diagnostic pop

- (NSUInteger)count {
    NASHI_UNIMPLEMENTED("NSSet.count");
}

- (id)member:(id)object {
    NASHI_UNIMPLEMENTED("NSSet.member(_:)");
}

- (NSEnumerator *)objectEnumerator {
    NASHI_UNIMPLEMENTED("NSSet.objectEnumerator()");
}

#pragma mark Creating

+ (instancetype)setWithObjects:(const id *)objects count:(NSUInteger)cnt {
    return [[[self alloc] initWithObjects:objects count:cnt] autorelease];
}

- (instancetype)initWithObject:(id)object {
    if (object == nil) {
        NASHI_UNIMPLEMENTED("NSSet.init(object:)");
    }
    return [self initWithObjects:&object count:1];
}

- (instancetype)initWithArray:(NSArray *)array {
    NSUInteger count;
    id *objects = objectsOf(array, &count);
    self = [self initWithObjects:objects count:count];
    free(objects);
    return self;
}

- (instancetype)initWithSet:(NSSet *)set {
    return [self initWithSet:set copyItems:NO];
}

// D12: with `flag` each member is replaced by its copy.
- (instancetype)initWithSet:(NSSet *)set copyItems:(BOOL)flag {
    id *members;
    NSUInteger count = membersOf(set, &members);
    if (flag) {
        for (NSUInteger index = 0; index < count; index++) {
            id copy = [members[index] copyWithZone:NULL];
            [members[index] release];
            members[index] = copy;
        }
    }
    self = [self initWithObjects:members count:count];
    releaseMembers(members, count);
    return self;
}

#pragma mark Copying

- (id)copyWithZone:(NSZone *)zone {
    return immutableCopy(self);
}

- (id)mutableCopyWithZone:(NSZone *)zone {
    return mutableCopy(self);
}

#pragma mark Reading

- (NSArray *)allObjects {
    id *members;
    NSUInteger count = membersOf(self, &members);
    NSArray *array = _NashiNewArray(members, count);
    releaseMembers(members, count);
    return [array autorelease];
}

// L6: the first member in the set's order.
- (id)anyObject {
    return [[self objectEnumerator] nextObject];
}

- (BOOL)containsObject:(id)anObject {
    return [self member:anObject] != nil;
}

// The Swift standard library reads a set that is not its own this way
// (stdlib/public/core/SetBridging.swift of the Swift project); the members are not retained.
- (void)getObjects:(id *)objects {
    NSUInteger count = [self count], index = 0;
    for (id member in [self objectEnumerator]) {
        if (index == count) {
            break;
        }
        objects[index++] = member;
    }
}

#pragma mark Comparing

// D27, Q3: the same number of distinct members, each held as often by both.
- (BOOL)isEqualToSet:(NSSet *)otherSet {
    if (otherSet == self) {
        return YES;
    }
    if (otherSet == nil || [otherSet count] != [self count]) {
        return NO;
    }
    for (id member in [self objectEnumerator]) {
        if (occurrences(self, member) != occurrences(otherSet, member)) {
            return NO;
        }
    }
    return YES;
}

// Q8: each member held at most as often by the receiver as by the other set.
- (BOOL)isSubsetOfSet:(NSSet *)otherSet {
    for (id member in [self objectEnumerator]) {
        if (occurrences(self, member) > occurrences(otherSet, member)) {
            return NO;
        }
    }
    return YES;
}

- (BOOL)intersectsSet:(NSSet *)otherSet {
    for (id member in [self objectEnumerator]) {
        if ([otherSet member:member] != nil) {
            return YES;
        }
    }
    return NO;
}

- (BOOL)isEqual:(id)object {
    if (object == self) {
        return YES;
    }
    return [object isKindOfClass:[NSSet class]] && [self isEqualToSet:object];
}

- (NSUInteger)hash {
    return [self count];
}

#pragma mark Deriving

// D28: an immutable set of the receiver's members and then the others.
static NSSet *adding(NSSet *set, const id *others, NSUInteger otherCount) {
    id *members;
    NSUInteger count = membersOf(set, &members);
    id *objects = allocated(count + otherCount, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        objects[index] = members[index];
    }
    for (NSUInteger index = 0; index < otherCount; index++) {
        objects[count + index] = others[index];
    }
    NSSet *result = newImmutable(objects, count + otherCount);
    free(objects);
    releaseMembers(members, count);
    return [result autorelease];
}

- (NSSet *)setByAddingObject:(id)anObject {
    if (anObject == nil) {
        NASHI_UNIMPLEMENTED("NSSet.adding(_:)");
    }
    return adding(self, &anObject, 1);
}

- (NSSet *)setByAddingObjectsFromSet:(NSSet *)other {
    id *members;
    NSUInteger count = membersOf(other, &members);
    NSSet *result = adding(self, members, count);
    releaseMembers(members, count);
    return result;
}

- (NSSet *)setByAddingObjectsFromArray:(NSArray *)other {
    NSUInteger count;
    id *objects = objectsOf(other, &count);
    NSSet *result = adding(self, objects, count);
    free(objects);
    return result;
}

#pragma mark Key-value coding

// D30, V1 to V3: a key that starts with "@" is the key of the rest for the root class's key-value
// coding of the set itself; any other key goes to each member, and the answers that are not nil
// make an immutable set.
- (id)valueForKey:(NSString *)key {
    NSUInteger length = [key length];
    if (length > 0 && [key characterAtIndex:0] == '@') {
        unichar *units = allocated(length - 1, sizeof(unichar));
        [key getCharacters:units range:(NSRange){1, length - 1}];
        NSString *rest = [[NSString alloc] initWithCharacters:units length:length - 1];
        free(units);
        id value = _NashiRootValueForKey(self, rest);
        [rest release];
        return value;
    }
    id *members;
    NSUInteger count = membersOf(self, &members), found = 0;
    id *values = allocated(count, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        if (![members[index] respondsToSelector:@selector(valueForKey:)]) {
            NASHI_UNIMPLEMENTED("NSObject.value(forKey:)");
        }
        id value = [members[index] valueForKey:key];
        if (value != nil) {
            values[found++] = value;
        }
    }
    NSSet *result = newImmutable(values, found);
    free(values);
    releaseMembers(members, count);
    return [result autorelease];
}

// D31, V4: the message goes on to each member.
- (void)setValue:(id)value forKey:(NSString *)key {
    id *members;
    NSUInteger count = membersOf(self, &members);
    for (NSUInteger index = 0; index < count; index++) {
        if (![members[index] respondsToSelector:@selector(setValue:forKey:)]) {
            NASHI_UNIMPLEMENTED("NSObject.setValue(_:forKey:)");
        }
        [members[index] setValue:value forKey:key];
    }
    releaseMembers(members, count);
}

#pragma mark Describing

- (NSString *)description {
    return _NashiDescriptionOfSet(self, nil, 0);
}

- (NSString *)descriptionWithLocale:(id)locale {
    return _NashiDescriptionOfSet(self, locale, 0);
}

#pragma mark Enumerating

- (void)enumerateObjectsUsingBlock:(void (__attribute__((noescape)) ^)(id, BOOL *))block {
    [self enumerateObjectsWithOptions:0 usingBlock:block];
}

// D24, E3: the members in the set's order whatever the options, until the block sets the flag.
- (void)enumerateObjectsWithOptions:(NSEnumerationOptions)opts usingBlock:(void (__attribute__((noescape)) ^)(id, BOOL *))block {
    id *members;
    NSUInteger count = membersOf(self, &members);
    BOOL stop = NO;
    for (NSUInteger index = 0; index < count && !stop; index++) {
        block(members[index], &stop);
    }
    releaseMembers(members, count);
}

- (NSSet *)objectsPassingTest:(BOOL (__attribute__((noescape)) ^)(id, BOOL *))predicate {
    return [self objectsWithOptions:0 passingTest:predicate];
}

// D25, E8: the members the test passes, the one of the call that sets the flag among them.
- (NSSet *)objectsWithOptions:(NSEnumerationOptions)opts passingTest:(BOOL (__attribute__((noescape)) ^)(id, BOOL *))predicate {
    id *members;
    NSUInteger count = membersOf(self, &members), found = 0;
    id *passing = allocated(count, sizeof(id));
    BOOL stop = NO;
    for (NSUInteger index = 0; index < count && !stop; index++) {
        if (predicate(members[index], &stop)) {
            passing[found++] = members[index];
        }
    }
    NSSet *result = newImmutable(passing, found);
    free(passing);
    releaseMembers(members, count);
    return [result autorelease];
}

// Through the enumerator, which a subclass overrides: the members before `state->state` are
// passed over again at each call, since the state cannot hold the enumerator.
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    NSEnumerator *members = [self objectEnumerator];
    for (NSUInteger skipped = 0; skipped < state->state; skipped++) {
        if ([members nextObject] == nil) {
            return 0;
        }
    }
    NSUInteger written = 0;
    id member;
    while (written < length && (member = [members nextObject]) != nil) {
        buffer[written++] = member;
    }
    state->state += written;
    state->itemsPtr = buffer;
    state->mutationsPtr = &state->extra[0];
    return written;
}

@end

#pragma mark - NSMutableSet

@implementation _NashiMutableSet

- (instancetype)init {
    return [super init];
}

// The capacity sizes the first table (D15): the smallest that holds that many members, as the
// oracle's order shows (N13); a capacity no table in memory holds leaves the set without one, to
// grow as any set does. The oracle's process ended for a negative one (C9).
- (instancetype)initWithCapacity:(NSUInteger)numItems {
    if ((NSInteger)numItems < 0) {
        NASHI_UNIMPLEMENTED("NSMutableSet.init(capacity:)");
    }
    self = [super initWithCapacity:numItems];
    if (numItems > 0) {
        _NashiTableReserve(&_table, numItems);
    }
    return self;
}

- (instancetype)initWithObjects:(const id *)objects count:(NSUInteger)cnt {
    self = [self initWithCapacity:cnt];
    for (NSUInteger index = 0; index < cnt; index++) {
        addMember(&_table, objects[index], "NSSet.init(objects:count:)");
    }
    return self;
}

- (NSUInteger)count {
    return _table.count;
}

- (id)member:(id)object {
    return lookUp(&_table, object);
}

- (NSEnumerator *)objectEnumerator {
    return [[[_NashiSetEnumerator alloc] initWithSet:self table:&_table] autorelease];
}

- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    return enumerateTable(&_table, &_mutations, state, buffer, length);
}

- (void)addObject:(id)object {
    if (object == nil) {
        NASHI_UNIMPLEMENTED("NSMutableSet.add(_:)");
    }
    if (insertAbsent(&_table, object, 1, YES)) {
        _mutations++;
    }
}

- (void)removeObject:(id)object {
    if (object == nil) {
        NASHI_UNIMPLEMENTED("NSMutableSet.remove(_:)");
    }
    NSUInteger bucket = _NashiTableFind(&_table, object, NULL);
    if (bucket != NSNotFound) {
        _mutations++;
        removeBucket(&_table, bucket);
    }
}

- (void)removeAllObjects {
    _mutations++;
    _NashiTableEmpty(&_table, releaseKey);
}

// Q6: an immutable set; one of two or more members keeps the buckets of this table, as the
// oracle's order shows (A2 construction orders).
- (id)copyWithZone:(NSZone *)zone {
    if (_table.count < 2) {
        return immutableCopy(self);
    }
    return immutableCopyAtSize(&_table);
}

// Q6: a mutable set in buckets of this table's size, as the oracle's order shows (A2
// construction orders: `a2_mset_added_mutablecopy_*_order`).
- (id)mutableCopyWithZone:(NSZone *)zone {
    _NashiMutableSet *copy = [[_NashiMutableSet alloc] initWithCapacity:0];
    _NashiTableCopyAtSize(&copy->_table, &_table, _table.size);
    retainKeys(&copy->_table);
    return copy;
}

- (void)dealloc {
    _NashiTableEmpty(&_table, releaseKey);
    [super dealloc];
}

@end

@implementation NSMutableSet

+ (BOOL)supportsSecureCoding { return YES; }

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSMutableSet class]) {
        return [_NashiMutableSet allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

- (instancetype)init {
    return [super init];
}

- (instancetype)initWithCapacity:(NSUInteger)numItems {
    return [super init];
}

// This designated initializer of a subclass that does not override it puts its members in with
// the primitive member.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)initWithObjects:(const id *)objects count:(NSUInteger)cnt {
    self = [self initWithCapacity:cnt];
    for (NSUInteger index = 0; index < cnt; index++) {
        if (objects[index] == nil) {
            NASHI_UNIMPLEMENTED("NSSet.init(objects:count:)");
        }
        [self addObject:objects[index]];
    }
    return self;
}
#pragma clang diagnostic pop

- (void)addObject:(id)object {
    NASHI_UNIMPLEMENTED("NSMutableSet.add(_:)");
}

- (void)removeObject:(id)object {
    NASHI_UNIMPLEMENTED("NSMutableSet.remove(_:)");
}

- (void)addObjectsFromArray:(NSArray *)array {
    NSUInteger count = [array count];
    for (NSUInteger index = 0; index < count; index++) {
        [self addObject:[array objectAtIndex:index]];
    }
}

- (void)removeAllObjects {
    id *members;
    NSUInteger count = membersOf(self, &members);
    for (NSUInteger index = 0; index < count; index++) {
        [self removeObject:members[index]];
    }
    releaseMembers(members, count);
}

// D38: the members of the other set are read first, so that the receiver may be the other.
- (void)unionSet:(NSSet *)otherSet {
    id *members;
    NSUInteger count = membersOf(otherSet, &members);
    for (NSUInteger index = 0; index < count; index++) {
        [self addObject:members[index]];
    }
    releaseMembers(members, count);
}

- (void)minusSet:(NSSet *)otherSet {
    id *members;
    NSUInteger count = membersOf(otherSet, &members);
    for (NSUInteger index = 0; index < count; index++) {
        [self removeObject:members[index]];
    }
    releaseMembers(members, count);
}

- (void)intersectSet:(NSSet *)otherSet {
    id *members;
    NSUInteger count = membersOf(self, &members);
    for (NSUInteger index = 0; index < count; index++) {
        if ([otherSet member:members[index]] == nil) {
            [self removeObject:members[index]];
        }
    }
    releaseMembers(members, count);
}

- (void)setSet:(NSSet *)otherSet {
    id *members;
    NSUInteger count = membersOf(otherSet, &members);
    [self removeAllObjects];
    for (NSUInteger index = 0; index < count; index++) {
        [self addObject:members[index]];
    }
    releaseMembers(members, count);
}

@end

#pragma mark - NSCountedSet

// A new counted set with the members and counters of a table.
static NSCountedSet *countedCopy(const NashiTable *table) {
    NSCountedSet *copy = [[NSCountedSet alloc] initWithCapacity:0];
    _NashiTableCopy(&copy->_table, table);
    retainKeys(&copy->_table);
    return copy;
}

// NSCoding.md Y19. Install the checked total, keeping the first equal member.
_Bool _NashiInsertCountedMember(NSCountedSet *set, id object, NSInteger count) {
    if (!insertAbsent(&set->_table, object, count, NO)) {
        NSUInteger bucket = _NashiTableFind(&set->_table, object, NULL);
        if (bucket == NSNotFound) return 0;
        set->_table.values[bucket] = (void *)(uintptr_t)count;
    }
    set->_mutations++;
    return 1;
}

@implementation NSCountedSet

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)init {
    return [self initWithCapacity:0];
}

// D16: the capacity sizes no table, unlike NSMutableSet's, as the oracle's order shows (N13); the
// oracle's process ended for a negative one (C9).
- (instancetype)initWithCapacity:(NSUInteger)numItems {
    if ((NSInteger)numItems < 0) {
        NASHI_UNIMPLEMENTED("NSCountedSet.init(capacity:)");
    }
    return [super initWithCapacity:numItems];
}

// C11, K6: each object of the C array is counted, repeats included; the table grows as they are
// added, sized by no count given beforehand (A2 construction orders).
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)initWithObjects:(const id *)objects count:(NSUInteger)cnt {
    self = [self initWithCapacity:cnt];
    for (NSUInteger index = 0; index < cnt; index++) {
        addCounted(&_table, objects[index], "NSSet.init(objects:count:)");
    }
    return self;
}
#pragma clang diagnostic pop

- (instancetype)initWithArray:(NSArray *)array {
    NSUInteger count;
    id *objects = objectsOf(array, &count);
    self = [self initWithObjects:objects count:count];
    free(objects);
    return self;
}

- (instancetype)initWithSet:(NSSet *)set {
    return [self initWithSet:set copyItems:NO];
}

- (NSUInteger)count {
    return _table.count;
}

- (id)member:(id)object {
    return lookUp(&_table, object);
}

// D23: each distinct object once, whatever its counter.
- (NSEnumerator *)objectEnumerator {
    return [[[_NashiSetEnumerator alloc] initWithSet:self table:&_table] autorelease];
}

- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    return enumerateTable(&_table, &_mutations, state, buffer, length);
}

// D22, L7: 0 for an object that is not a member.
- (NSUInteger)countForObject:(id)object {
    if (object == nil) {
        return 0;
    }
    NSUInteger bucket = _NashiTableFind(&_table, object, NULL);
    return bucket == NSNotFound ? 0 : counterAt(&_table, bucket);
}

// D39, M2: the counter of an equal member goes up; the member stays the first added.
- (void)addObject:(id)object {
    if (object == nil) {
        NASHI_UNIMPLEMENTED("NSCountedSet.add(_:)");
    }
    _mutations++;
    addCounted(&_table, object, "NSCountedSet.add(_:)");
}

// D40, M4: the counter goes down, the object goes at 0, and an absent object changes nothing.
- (void)removeObject:(id)object {
    if (object == nil) {
        NASHI_UNIMPLEMENTED("NSCountedSet.remove(_:)");
    }
    NSUInteger bucket = _NashiTableFind(&_table, object, NULL);
    if (bucket == NSNotFound) {
        return;
    }
    _mutations++;
    NSUInteger counter = counterAt(&_table, bucket);
    if (counter > 1) {
        _table.values[bucket] = (void *)(uintptr_t)(counter - 1);
    } else {
        removeCountedBucket(&_table, bucket);
    }
}

- (void)removeAllObjects {
    _mutations++;
    _NashiTableEmpty(&_table, releaseKey);
}

// M8: each object stays as often as the set that holds it fewer times holds it.
- (void)intersectSet:(NSSet *)otherSet {
    id *members;
    NSUInteger count = membersOf(self, &members);
    for (NSUInteger index = 0; index < count; index++) {
        NSUInteger kept = occurrences(otherSet, members[index]);
        while ([self countForObject:members[index]] > kept) {
            [self removeObject:members[index]];
        }
    }
    releaseMembers(members, count);
}

// Q7: either copy is a counted set with the counters as they are now.
- (id)copyWithZone:(NSZone *)zone {
    return countedCopy(&_table);
}

- (id)mutableCopyWithZone:(NSZone *)zone {
    return countedCopy(&_table);
}

- (void)dealloc {
    _NashiTableEmpty(&_table, releaseKey);
    [super dealloc];
}

@end
