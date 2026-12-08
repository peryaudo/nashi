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
}
