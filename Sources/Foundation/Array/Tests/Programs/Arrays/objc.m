// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Arrays, with automatic reference counting: `for ... in`
// over an array, the subscripts, and members of NSArray reached through a subclass that
// overrides only the primitive members. It makes no block.

#import "Helpers.h"
#include <stdio.h>
#include <string.h>

static long checks;

void ATCheck(int holds, const char *what, const char *file, int line) {
    checks += 1;
    if (!holds) {
        printf("FAILED (%s:%d): %s\n", file, line, what);
        fflush(stdout);
    }
}

long ATChecks(void) {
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

@implementation ATBox

- (NSString *)description {
    return text("BOX");
}

@end

@implementation ATOnlyD

- (NSString *)description {
    return text("D");
}

@end

@implementation ATWithL

- (NSString *)descriptionWithLocale:(id)locale {
    return text("L");
}

@end

@implementation ATWithI

- (NSString *)descriptionWithLocale:(id)locale indent:(NSUInteger)level {
    return text("I");
}

@end

@implementation ATTriple {
    long _reads;
}

- (NSUInteger)count {
    return 3;
}

- (id)objectAtIndex:(NSUInteger)index {
    _reads += 1;
    return text(index == 1 ? "y" : "x");
}

- (long)reads {
    return _reads;
}

@end

void ATObjectiveCChecks(void) {
    ATTriple *triple = [[ATTriple alloc] init];
    NSString *x = text("x"), *y = text("y"), *z = text("z");
    CHECK([triple indexOfObject:y] == 1 && [triple indexOfObject:z] == NSNotFound, "indexOfObject: through the primitive members");
    CHECK([triple containsObject:x] && ![triple containsObject:z], "containsObject: through the primitive members");
    CHECK([triple reads] > 0, "the members read the elements through objectAtIndex:");
    CHECK([[triple lastObject] isEqual:x] && [[triple firstObject] isEqual:x], "firstObject and lastObject through the primitive members");
    id same[3] = {x, y, x};
    NSArray *equal = [[NSArray alloc] initWithObjects:same count:3];
    CHECK(([triple isEqualToArray:equal] && [triple hash] == 3), "isEqualToArray: and the hash, the count");
    NSArray *middle = [triple subarrayWithRange:(NSRange){1, 2}];
    CHECK(middle.count == 2 && [middle[0] isEqual:y] && [middle[1] isEqual:x], "subarrayWithRange: through the primitive members");
    NSUInteger seen = 0;
    for (NSString *element in triple) {
        seen += element.length;
    }
    CHECK(seen == 3, "for ... in over a subclass");

    NSMutableArray *mutable = [[NSMutableArray alloc] initWithCapacity:0];
    [mutable addObject:x];
    [mutable addObject:y];
    [mutable insertObject:z atIndex:0];
    CHECK(mutable.count == 3 && mutable[0] == z && mutable[2] == y, "addObject:, insertObject:atIndex: and the subscript");
    mutable[3] = x;
    CHECK(mutable.count == 4 && mutable[3] == x, "the subscript at the count appends");
    [mutable removeObjectAtIndex:0];
    [mutable removeLastObject];
    CHECK(mutable.count == 2 && mutable[0] == x && mutable[1] == y, "removeObjectAtIndex: and removeLastObject");
    NSUInteger walked = 0;
    for (NSString *element in mutable) {
        walked += element == x || element == y;
    }
    CHECK(walked == 2, "for ... in over a mutable array");
    NSFastEnumerationState state;
    memset(&state, 0, sizeof state);
    __unsafe_unretained id buffer[4];
    NSUInteger got = [mutable countByEnumeratingWithState:&state objects:buffer count:4];
    unsigned long before = *state.mutationsPtr;
    [mutable addObject:z];
    CHECK(got == 2 && *state.mutationsPtr != before, "a change of the array changes the count of mutations it handed out");
    NSArray *copy = [mutable copy];
    CHECK(![copy isKindOfClass:[NSMutableArray class]] && [copy isEqual:mutable] && [copy copy] == copy, "the copy of a mutable array is immutable, and its copy is itself");
}
