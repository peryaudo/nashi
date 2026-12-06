// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Dictionaries, with automatic reference counting: `for ...
// in` over a dictionary, the count of mutations a mutable dictionary hands to fast enumeration,
// the keyed subscripts, and every member of the two heads of the class cluster reached through
// a subclass that overrides only the primitive members. It makes no block, so the program links
// without the Blocks runtime, as a probe does.

#import "Helpers.h"
#include <stdio.h>
#include <string.h>

static long checks;

void DTCheck(int holds, const char *what, const char *file, int line) {
    checks += 1;
    if (!holds) {
        printf("FAILED (%s:%d): %s\n", file, line, what);
        fflush(stdout);
    }
}

long DTChecks(void) {
    return checks;
}

static NSString *text(const char *characters) {
    unichar units[64];
    NSUInteger length = strlen(characters);
    for (NSUInteger index = 0; index < length; index++) {
        units[index] = (unichar)characters[index];
    }
    return [[NSString alloc] initWithCharacters:units length:length];
}

@interface NSArray (DTDescription)
- (NSString *)descriptionWithLocale:(id)locale indent:(NSUInteger)level;
@end

NSString *DTDescribeArray(NSArray *array, NSUInteger level) {
    return [array descriptionWithLocale:nil indent:level];
}

@implementation DTPair

- (NSUInteger)count {
    return 2;
}

- (id)objectAtIndex:(NSUInteger)index {
    return text(index == 0 ? "x" : "y");
}

@end

@implementation DTDescribed

- (NSString *)description {
    return text("D");
}

- (NSString *)descriptionWithLocale:(id)locale {
    return text("L");
}

- (NSString *)descriptionWithLocale:(id)locale indent:(NSUInteger)level {
    return text("I");
}

@end

// A value with an order of its own, compared by a selector.
@interface DTRank : NSObject
@property (nonatomic, readonly) long rank;
- (instancetype)initWithRank:(long)rank;
- (NSInteger)compareRank:(DTRank *)other;
@end

@implementation DTRank

- (instancetype)initWithRank:(long)rank {
    self = [super init];
    _rank = rank;
    return self;
}

- (NSInteger)compareRank:(DTRank *)other {
    return self.rank < other.rank ? -1 : (self.rank > other.rank ? 1 : 0);
}

- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:[DTRank class]] && ((DTRank *)object).rank == self.rank;
}

- (NSUInteger)hash {
    return (NSUInteger)self.rank;
}

@end

@implementation DTDictionary {
    NSDictionary *_entries;
}

- (instancetype)init {
    return [super init];
}

- (instancetype)initWithEntries:(NSDictionary *)entries {
    self = [self init];
    _entries = [entries copy];
    return self;
}

- (NSUInteger)count {
    return [_entries count];
}

- (id)objectForKey:(id)aKey {
    _lookups += 1;
    return [_entries objectForKey:aKey];
}

- (NSEnumerator *)keyEnumerator {
    return [_entries keyEnumerator];
}

@end

@implementation DTMutableDictionary {
    NSMutableDictionary *_entries;
}

- (instancetype)init {
    self = [super init];
    _entries = [[NSMutableDictionary alloc] init];
    return self;
}

- (instancetype)initWithCapacity:(NSUInteger)numItems {
    self = [super initWithCapacity:numItems];
    _entries = [[NSMutableDictionary alloc] init];
    return self;
}

- (NSUInteger)count {
    return [_entries count];
}

- (id)objectForKey:(id)aKey {
    return [_entries objectForKey:aKey];
}

- (NSEnumerator *)keyEnumerator {
    return [_entries keyEnumerator];
}

- (void)setObject:(id)anObject forKey:(id<NSCopying>)aKey {
    [_entries setObject:anObject forKey:aKey];
}

- (void)removeObjectForKey:(id)aKey {
    [_entries removeObjectForKey:aKey];
}

@end

@implementation DTEnumerated

- (void)enumerateKeysAndObjectsUsingBlock:(void (__attribute__((noescape)) ^)(id, id, BOOL *))block {
    _plainEnumerations += 1;
    [super enumerateKeysAndObjectsUsingBlock:block];
}

- (void)enumerateKeysAndObjectsWithOptions:(NSEnumerationOptions)opts usingBlock:(void (__attribute__((noescape)) ^)(id, id, BOOL *))block {
    _optionEnumerations += 1;
    [super enumerateKeysAndObjectsWithOptions:opts usingBlock:block];
}

@end

@implementation DTBareDictionary
@end

@implementation DTBareMutableDictionary
@end

void DTObjectiveCChecks(void) {
    NSString *a = text("a"), *b = text("b"), *c = text("c"), *d = text("d");
    DTRank *one = [[DTRank alloc] initWithRank:1], *two = [[DTRank alloc] initWithRank:2], *three = [[DTRank alloc] initWithRank:3];
    id keys[] = {a, b, c};
    id values[] = {three, one, two};
    NSDictionary *dictionary = [[NSDictionary alloc] initWithObjects:values forKeys:keys count:3];

    NSUInteger seen = 0;
    BOOL found = YES;
    for (id key in dictionary) {
        seen += 1;
        found = found && [dictionary objectForKey:key] != nil;
    }
    CHECK(seen == 3 && found, "for ... in over a dictionary yields each key once");
    CHECK(dictionary[a] == three && dictionary[d] == nil, "the keyed subscript reads the value of a key");

    NSMutableDictionary *mutable = [[NSMutableDictionary alloc] init];
    mutable[a] = one;
    mutable[b] = two;
    CHECK([mutable count] == 2 && mutable[b] == two, "the keyed subscript sets a value");
    mutable[b] = nil;
    CHECK([mutable count] == 1 && mutable[b] == nil, "setting nil through the keyed subscript removes the entry");
    NSFastEnumerationState state;
    memset(&state, 0, sizeof state);
    id __unsafe_unretained buffer[4];
    CHECK([mutable countByEnumeratingWithState:&state objects:buffer count:4] == 1 && state.mutationsPtr != NULL, "fast enumeration hands out the count of mutations");
    unsigned long before = *state.mutationsPtr;
    (void)[mutable objectForKey:a];
    [mutable removeObjectForKey:c];
    CHECK(*state.mutationsPtr == before, "a lookup and the removal of a missing key change nothing");
    [mutable setObject:three forKey:c];
    unsigned long added = *state.mutationsPtr;
    CHECK(added != before, "setting a value counts as a mutation");
    [mutable removeObjectForKey:c];
    CHECK(*state.mutationsPtr != added, "removing an entry counts as a mutation");

    DTDictionary *sub = [[DTDictionary alloc] initWithEntries:dictionary];
    CHECK([sub count] == 3 && [[sub allKeys] count] == 3 && [[sub allValues] count] == 3, "the keys and values of a subclass, through its primitive members");
    CHECK([sub isEqual:dictionary] && [dictionary isEqual:sub] && [sub hash] == 3, "a subclass equals a dictionary of the same entries, and its hash is its count");
    id copy = [sub copy];
    CHECK(copy != sub && [copy isEqual:dictionary] && ![copy isKindOfClass:[NSMutableDictionary class]], "the copy of a subclass is an immutable dictionary of its entries");
    NSMutableDictionary *mutableCopy = [sub mutableCopy];
    [mutableCopy setObject:one forKey:d];
    CHECK([mutableCopy count] == 4 && [sub count] == 3, "the mutable copy of a subclass is mutable and its own");
    seen = 0;
    for (id key in sub) {
        seen += [dictionary objectForKey:key] != nil;
    }
    CHECK(seen == 3, "for ... in over a subclass yields its keys through its key enumerator");
    CHECK([[[sub objectEnumerator] allObjects] count] == 3, "the value enumerator of a subclass");
    CHECK([[sub description] isEqual:[dictionary description]], "a subclass describes itself as a dictionary of its entries");
    NSArray *sorted = [sub keysSortedByValueUsingSelector:@selector(compareRank:)];
    CHECK([sorted count] == 3 && [sorted objectAtIndex:0] == b && [sorted objectAtIndex:1] == c && [sorted objectAtIndex:2] == a, "keys sorted by their values with a selector");

    DTMutableDictionary *mutableSub = [[DTMutableDictionary alloc] init];
    [mutableSub addEntriesFromDictionary:dictionary];
    CHECK([mutableSub count] == 3 && [mutableSub isEqual:dictionary], "addEntriesFromDictionary: through setObject:forKey:");
    [mutableSub setValue:nil forKey:a];
    [mutableSub setObject:nil forKeyedSubscript:b];
    CHECK([mutableSub count] == 1, "setValue:forKey: and the keyed subscript remove through removeObjectForKey:");
    [mutableSub setDictionary:dictionary];
    CHECK([mutableSub count] == 3, "setDictionary: through the primitive members");
    [mutableSub setDictionary:mutableSub];
    CHECK([mutableSub count] == 3 && [mutableSub isEqual:dictionary], "setDictionary: with the receiver keeps its entries");
    [mutableSub removeObjectsForKeys:[mutableSub allKeys]];
    CHECK([mutableSub count] == 0, "removeObjectsForKeys: through removeObjectForKey:");
    [mutableSub setObject:one forKey:a];
    [mutableSub removeAllObjects];
    CHECK([mutableSub count] == 0, "removeAllObjects through the primitive members");
    DTMutableDictionary *filled = [[DTMutableDictionary alloc] initWithObjects:values forKeys:keys count:3];
    CHECK([filled count] == 3 && [filled objectForKey:a] == three, "the designated initializer of a mutable subclass puts its entries in with setObject:forKey:");
}
