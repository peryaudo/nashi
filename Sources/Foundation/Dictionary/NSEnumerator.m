// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsenumerator: the abstract class whose
// subclasses override `nextObject`. `allObjects` answers the objects not yet returned and leaves
// the enumerator exhausted (docs/spec/Foundation/NSDictionary.md, D20), and fast enumeration
// hands out one object at a time from `nextObject`. An instance of the class itself has no
// objects to answer: the oracle's process ended at its `nextObject` (O2), and here the member is
// unimplemented.

#import <Foundation/NSEnumerator.h>
#import "../Bridge/Collections.h"
#import "../Root/NashiUnimplemented.h"
#include <stdint.h>
#include <stdlib.h>

@implementation NSEnumerator

- (id)nextObject {
    NASHI_UNIMPLEMENTED("NSEnumerator.nextObject()");
}

- (NSArray *)allObjects {
    NSUInteger count = 0, capacity = 0;
    id *objects = NULL;
    for (id object = [self nextObject]; object != nil; object = [self nextObject]) {
        if (count == capacity) {
            capacity = capacity == 0 ? 16 : capacity * 2;
            if (capacity > SIZE_MAX / sizeof(id) || (objects = realloc(objects, capacity * sizeof(id))) == NULL) {
                abort();
            }
        }
        objects[count++] = [object retain];
    }
    NSArray *array = _NashiNewArray(objects, count);
    for (NSUInteger index = 0; index < count; index++) {
        [objects[index] release];
    }
    free(objects);
    return [array autorelease];
}

// One object at each call, the one `nextObject` answers; the enumerator counts no mutations of
// its own, so the pointer for them names a word of the state.
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    state->itemsPtr = buffer;
    state->mutationsPtr = &state->extra[0];
    if (length == 0) {
        return 0;
    }
    id object = [self nextObject];
    if (object == nil) {
        return 0;
    }
    buffer[0] = object;
    return 1;
}

@end
