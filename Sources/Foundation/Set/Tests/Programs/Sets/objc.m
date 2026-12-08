// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Sets, with automatic reference counting: `for ... in` over
// a set, the count of mutations a mutable set hands to fast enumeration, the null object as
// Objective-C and the Swift runtime ask for it, and every member of the two heads of the class
// cluster reached through a subclass that overrides only the primitive members. It makes no
// block, so the program links without the Blocks runtime, as a probe does.

#import "Helpers.h"
#include <stdio.h>
#include <string.h>

static long checks;

void STCheck(int holds, const char *what, const char *file, int line) {
    checks += 1;
    if (!holds) {
        printf("FAILED (%s:%d): %s\n", file, line, what);
        fflush(stdout);
    }
}

long STChecks(void) {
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

// What the Swift standard library sends to a set that is not its own.
@interface NSSet (STStandardLibrary)
- (void)getObjects:(id __unsafe_unretained *)objects;
@end

@implementation STSet {
    NSSet *_members;
}

- (instancetype)init {
    return [super init];
}

- (instancetype)initWithMembers:(NSSet *)members {
    self = [self init];
    _members = [members copy];
    return self;
}

- (NSUInteger)count {
    return [_members count];
}

- (id)member:(id)object {
    _lookups += 1;
    return [_members member:object];
}

- (NSEnumerator *)objectEnumerator {
    return [_members objectEnumerator];
}

@end

@implementation STEnumerated

- (void)enumerateObjectsUsingBlock:(void (__attribute__((noescape)) ^)(id, BOOL *))block {
    _plainEnumerations += 1;
    [super enumerateObjectsUsingBlock:block];
}

- (void)enumerateObjectsWithOptions:(NSEnumerationOptions)opts usingBlock:(void (__attribute__((noescape)) ^)(id, BOOL *))block {
    _optionEnumerations += 1;
    [super enumerateObjectsWithOptions:opts usingBlock:block];
}

@end

@implementation STMutableSet {
    NSMutableSet *_members;
}

- (instancetype)init {
    self = [super init];
    _members = [[NSMutableSet alloc] init];
    return self;
}

- (instancetype)initWithCapacity:(NSUInteger)numItems {
    self = [super initWithCapacity:numItems];
    _members = [[NSMutableSet alloc] init];
    return self;
}

- (NSUInteger)count {
    return [_members count];
}

- (id)member:(id)object {
    return [_members member:object];
}

- (NSEnumerator *)objectEnumerator {
    return [_members objectEnumerator];
}

- (void)addObject:(id)object {
    [_members addObject:object];
}

- (void)removeObject:(id)object {
    [_members removeObject:object];
}

@end

@implementation STBareSet
@end

@implementation STBareMutableSet
@end

// What an STMeddler does to its set the next time it is sent isEqual:.
typedef enum { STLeave, STRemoveVictim, STRemoveItself, STAddMany } STMeddling;

static long meddlerDeallocs;

// An object whose hash is the same for all of its class, so that every one is compared with the
// ones before it in the table, and whose isEqual: changes the set it is a member of once armed.
@interface STMeddler : NSObject
- (instancetype)initWithNumber:(NSUInteger)number;
@property (nonatomic, readonly) NSUInteger number;
@property (nonatomic) long hashes;
@property (nonatomic) STMeddling meddling;
@property (nonatomic, unsafe_unretained) NSMutableSet *set;
@property (nonatomic, strong) id victim;
// Whether the next hash it is sent removes the victim from the set.
@property (nonatomic) BOOL hashRemovesVictim;
@end

@implementation STMeddler

- (instancetype)initWithNumber:(NSUInteger)number {
    self = [super init];
    _number = number;
    return self;
}

- (NSUInteger)hash {
    _hashes += 1;
    if (_hashRemovesVictim) {
        _hashRemovesVictim = NO;
        [_set removeObject:_victim];
    }
    return 7;
}

- (BOOL)isEqual:(id)other {
    STMeddling meddling = _meddling;
    _meddling = STLeave;
    NSMutableSet *set = _set;
    if (meddling == STRemoveVictim) {
        [set removeObject:_victim];
    } else if (meddling == STRemoveItself) {
        [set removeObject:self];
    } else if (meddling == STAddMany) {
        for (NSUInteger number = 100; number < 120; number++) {
            [set addObject:[[STMeddler alloc] initWithNumber:number]];
        }
    }
    return [other isKindOfClass:[STMeddler class]] && [(STMeddler *)other number] == _number;
}

- (void)dealloc {
    meddlerDeallocs += 1;
}

@end

// Whether every member of the set is found as itself and enumerating it yields its count.
static BOOL whole(NSSet *set) {
    NSUInteger seen = 0;
    BOOL found = YES;
    for (id member in set) {
        seen += 1;
        found = found && [set member:member] == member;
    }
    return found && seen == [set count];
}

// A set whose members change it from isEqual: while it searches its table.
static void reentrancyChecks(void) {
    NSMutableSet *set = [[NSMutableSet alloc] init];
    STMeddler *meddlers[5];
    for (NSUInteger number = 0; number < 5; number++) {
        meddlers[number] = [[STMeddler alloc] initWithNumber:number];
        meddlers[number].set = set;
        [set addObject:meddlers[number]];
    }
    long hashes = 0;
    for (NSUInteger number = 0; number < 5; number++) {
        hashes += meddlers[number].hashes;
    }
    CHECK(hashes == 9, "each member is sent hash when it goes in, and the four held at the growth at the 4th once more");

    STMeddler *first = meddlers[0], *victim = meddlers[3];
    first.meddling = STRemoveVictim;
    first.victim = victim;
    STMeddler *newcomer = [[STMeddler alloc] initWithNumber:5];
    [set addObject:newcomer];
    CHECK([set count] == 5 && [set member:newcomer] == newcomer && [set member:victim] == nil && whole(set),
          "a member removed by isEqual: during addObject: leaves the set whole, with the new member");
    first.victim = nil;

    long deallocs = meddlerDeallocs;
    @autoreleasepool {
        STMeddler *leaving = [[STMeddler alloc] initWithNumber:6];
        leaving.set = set;
        [set addObject:leaving];
        leaving.meddling = STRemoveItself;
    }
    [set addObject:[[STMeddler alloc] initWithNumber:7]];
    CHECK([set count] == 6 && meddlerDeallocs == deallocs + 1 && whole(set),
          "a member that removes itself from isEqual: goes once the search is past it");

    STMeddler *second = meddlers[1];
    second.meddling = STAddMany;
    [set addObject:[[STMeddler alloc] initWithNumber:8]];
    CHECK([set count] == 27 && whole(set), "members added by isEqual: during addObject: grow the set, which stays whole");
    [set removeObject:[[STMeddler alloc] initWithNumber:110]];
    CHECK([set count] == 26 && whole(set), "removing after the growth leaves the set whole");

    second.meddling = STRemoveVictim;
    second.victim = meddlers[4];
    [set removeObject:[[STMeddler alloc] initWithNumber:8]];
    CHECK([set count] == 24 && [set member:meddlers[4]] == nil && whole(set),
          "a member removed by isEqual: during removeObject: leaves the set whole, without either");
    second.victim = nil;

    NSMutableSet *small = [[NSMutableSet alloc] init];
    STMeddler *held[3];
    for (NSUInteger number = 0; number < 3; number++) {
        held[number] = [[STMeddler alloc] initWithNumber:number];
        held[number].set = small;
        [small addObject:held[number]];
    }
    held[0].victim = held[2];
    held[0].hashRemovesVictim = YES;
    STMeddler *fourth = [[STMeddler alloc] initWithNumber:3];
    [small addObject:fourth];
    CHECK([small count] == 3 && [small member:held[2]] == nil && [small member:fourth] == fourth && whole(small),
          "a member removed by hash while the table grows leaves the set whole, with the new member");
    held[0].victim = nil;

    NSCountedSet *counted = [[NSCountedSet alloc] init];
    char name[] = "member a";
    for (NSUInteger number = 0; number < 12; number++) {
        name[7] = (char)('a' + number);
        for (NSUInteger time = 0; time <= number % 3; time++) {
            [counted addObject:text(name)];
        }
    }
    for (NSUInteger number = 0; number < 6; number++) {
        name[7] = (char)('a' + number);
        [counted removeObject:text(name)];
    }
    NSCountedSet *copy = [counted copy];
    BOOL same = [copy count] == [counted count];
    for (id member in counted) {
        same = same && [copy countForObject:member] == [counted countForObject:member];
    }
    CHECK(same && [[copy allObjects] isEqual:[[[NSCountedSet alloc] initWithSet:counted] allObjects]],
          "the copy of a counted set has its counters, in the order a new set of its members has");
}

void STNilMember(void) {
    id objects[] = {text("a"), nil};
    (void)[[NSSet alloc] initWithObjects:objects count:2];
}

void STObjectiveCChecks(void) {
    NSString *a = text("a"), *b = text("b"), *c = text("c"), *d = text("d");
    id objects[] = {a, b, c};
    NSSet *set = [[NSSet alloc] initWithObjects:objects count:3];

    NSUInteger seen = 0;
    BOOL found = YES;
    for (id member in set) {
        seen += 1;
        found = found && [set member:member] == member;
    }
    CHECK(seen == 3 && found, "for ... in over a set yields each member once");
    NSSet *one = [NSSet setWithObjects:objects count:1];
    seen = 0;
    for (id member in one) {
        seen += member == a;
    }
    CHECK(seen == 1 && [one count] == 1, "for ... in over a set of one");
    __unsafe_unretained id written[3] = {nil, nil, nil};
    [set getObjects:written];
    CHECK(written[0] != nil && written[1] != nil && written[2] != nil && [set containsObject:written[2]], "getObjects: writes the members");

    NSMutableSet *mutable = [[NSMutableSet alloc] init];
    [mutable addObject:a];
    NSFastEnumerationState state;
    memset(&state, 0, sizeof state);
    id __unsafe_unretained buffer[4];
    CHECK([mutable countByEnumeratingWithState:&state objects:buffer count:4] == 1 && state.mutationsPtr != NULL, "fast enumeration hands out the count of mutations");
    unsigned long before = *state.mutationsPtr;
    (void)[mutable member:a];
    [mutable addObject:a];
    [mutable removeObject:b];
    CHECK(*state.mutationsPtr == before, "a lookup, adding a member and removing an absent object change nothing");
    [mutable addObject:b];
    unsigned long added = *state.mutationsPtr;
    CHECK(added != before, "adding an object counts as a mutation");
    [mutable removeObject:b];
    CHECK(*state.mutationsPtr != added, "removing a member counts as a mutation");

    NSCountedSet *counted = [[NSCountedSet alloc] initWithCapacity:0];
    [counted addObject:a];
    memset(&state, 0, sizeof state);
    CHECK([counted countByEnumeratingWithState:&state objects:buffer count:4] == 1 && state.mutationsPtr != NULL, "fast enumeration of a counted set");
    before = *state.mutationsPtr;
    [counted addObject:a];
    CHECK(*state.mutationsPtr != before && [counted count] == 1 && [counted countForObject:a] == 2, "raising a counter counts as a mutation");

    CHECK([NSNull null] == [[NSNull alloc] init] && [NSNull null] == [[NSNull null] copy], "+null, alloc and copy give the one object");
    CHECK([[[NSNull null] description] isEqual:text("<null>")], "the null object describes itself as <null>");

    STSet *sub = [[STSet alloc] initWithMembers:set];
    CHECK([sub count] == 3 && [[sub allObjects] count] == 3 && [sub containsObject:b] && ![sub containsObject:d], "the members of a subclass, through its primitive members");
    CHECK([sub isEqual:set] && [set isEqual:sub] && [sub isEqualToSet:set] && [sub hash] == 3, "a subclass equals a set of the same members, and its hash is its count");
    CHECK([sub isSubsetOfSet:set] && [sub intersectsSet:set] && [sub anyObject] != nil, "inclusion through the primitive members");
    id copy = [sub copy];
    CHECK(copy != sub && [copy isEqual:set] && ![copy isKindOfClass:[NSMutableSet class]], "the copy of a subclass is an immutable set of its members");
    NSMutableSet *mutableCopy = [sub mutableCopy];
    [mutableCopy addObject:d];
    CHECK([mutableCopy count] == 4 && [sub count] == 3, "the mutable copy of a subclass is mutable and its own");
    seen = 0;
    for (id member in sub) {
        seen += [set member:member] != nil;
    }
    CHECK(seen == 3, "for ... in over a subclass yields its members through its enumerator");
    CHECK([[sub description] isEqual:[set description]], "a subclass describes itself as a set of its members");
    CHECK([[sub setByAddingObject:d] count] == 4 && [[sub setByAddingObjectsFromSet:set] count] == 3, "deriving sets from a subclass");

    STMutableSet *mutableSub = [[STMutableSet alloc] init];
    [mutableSub unionSet:set];
    CHECK([mutableSub count] == 3 && [mutableSub isEqual:set], "unionSet: through addObject:");
    [mutableSub minusSet:one];
    CHECK([mutableSub count] == 2 && ![mutableSub containsObject:a], "minusSet: through removeObject:");
    [mutableSub intersectSet:one];
    CHECK([mutableSub count] == 0, "intersectSet: through removeObject:");
    [mutableSub setSet:set];
    CHECK([mutableSub count] == 3, "setSet: through the primitive members");
    [mutableSub setSet:mutableSub];
    CHECK([mutableSub count] == 3 && [mutableSub isEqual:set], "setSet: with the receiver keeps its members");
    [mutableSub unionSet:mutableSub];
    CHECK([mutableSub count] == 3, "unionSet: with the receiver keeps its members");
    [mutableSub removeAllObjects];
    CHECK([mutableSub count] == 0, "removeAllObjects through removeObject:");
    [mutableSub addObjectsFromArray:[set allObjects]];
    CHECK([mutableSub count] == 3, "addObjectsFromArray: through addObject:");
    STMutableSet *filled = [[STMutableSet alloc] initWithObjects:objects count:3];
    CHECK([filled count] == 3 && [filled member:a] == a, "the designated initializer of a mutable subclass puts its members in with addObject:");
    reentrancyChecks();
}
