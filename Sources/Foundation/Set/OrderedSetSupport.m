// SPDX-License-Identifier: Apache-2.0
// NSObject's Swift description sends this message (docs/spec/Foundation/NSOrderedSet.md T1, T4).
#import <Foundation/NSString.h>
#import <Foundation/NSFastEnumeration.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface NSOrderedSet : NSObject
- (NSUInteger)count;
- (id)objectAtIndex:(NSUInteger)index;
- (NSString *)descriptionWithLocale:(id)locale;
@end

@implementation NSOrderedSet (NashiDescription)
- (NSString *)description {
    return [self descriptionWithLocale:nil];
}

- (NSString *)debugDescription {
    return [self description];
}
@end

// NSFastEnumeration writes unretained pointers. The iterator holds its immutable
// snapshot for the whole walk (NSOrderedSet.md E5, E6).
__attribute__((visibility("hidden")))
NSUInteger _NashiOrderedSetBatch(NSOrderedSet *set, NSFastEnumerationState *state, id *objects, NSUInteger length) {
    NSUInteger count = [set count], written = 0;
    while (state->state < count && written < length) {
        objects[written++] = [set objectAtIndex:state->state++];
    }
    state->itemsPtr = objects;
    state->mutationsPtr = &state->extra[0];
    return written;
}
