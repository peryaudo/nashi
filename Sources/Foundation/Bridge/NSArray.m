// SPDX-License-Identifier: Apache-2.0
// NSArray as far as the bridge to Swift's Array needs it
// (https://developer.apple.com/documentation/foundation/nsarray). The class is the abstract
// head of a class cluster: it answers everything here through the two primitive methods,
// `count` and `objectAtIndex:`, which a subclass overrides. Allocating the class itself gives
// an instance of the one concrete class of this file, an immutable array that retains its
// elements; a copy of any other array is such an instance too.
//
// NSMutableArray (https://developer.apple.com/documentation/foundation/nsmutablearray) is
// the abstract head of the mutable half of the cluster. Allocating the class itself gives an
// instance of the concrete mutable class of this file, which `init` leaves empty; nothing can
// be put into one yet, because the primitive methods that change an array are unimplemented.
//
// Where the documentation says a method raises an exception (an index or a range beyond the
// end, a primitive method that no subclass overrides), the member is unimplemented: there is
// no NSException yet.

#import <Foundation/NSArray.h>
#import <Foundation/NSRange.h>
#import "../Root/NashiUnimplemented.h"
#include <stdint.h>
#include <stdlib.h>

static BOOL holds(NSUInteger count, NSRange range) {
    return range.location <= count && range.length <= count - range.location;
}

@interface _NashiObjectArray : NSArray {
  @package
    NSUInteger _count;
    id *_objects;
}
@end

@implementation _NashiObjectArray

- (NSUInteger)count {
    return _count;
}

- (id)objectAtIndex:(NSUInteger)index {
    if (index >= _count) {
        NASHI_UNIMPLEMENTED("NSArray.object(at:)");
    }
    return _objects[index];
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

// The receiver never changes, so every element is handed out at once, from its own storage.
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    static unsigned long unchanged;
    if (state->state != 0) {
        return 0;
    }
    state->state = 1;
    state->itemsPtr = _objects;
    state->mutationsPtr = &unchanged;
    return _count;
}

- (void)dealloc {
    for (NSUInteger index = 0; index < _count; index++) {
        [_objects[index] release];
    }
    free(_objects);
    [super dealloc];
}

@end

@implementation NSArray

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSArray class]) {
        return [_NashiObjectArray allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

- (instancetype)init {
    return [super init];
}

- (NSUInteger)count {
    NASHI_UNIMPLEMENTED("NSArray.count");
}

- (id)objectAtIndex:(NSUInteger)index {
    NASHI_UNIMPLEMENTED("NSArray.object(at:)");
}

// The copy is immutable whatever the receiver is, so it takes the elements as they are now.
- (id)copyWithZone:(NSZone *)zone {
    NSUInteger count = [self count];
    _NashiObjectArray *copy = [[_NashiObjectArray alloc] init];
    if (count > 0) {
        if (count > SIZE_MAX / sizeof(id) || (copy->_objects = malloc(count * sizeof(id))) == NULL) {
            abort();
        }
        for (NSUInteger index = 0; index < count; index++) {
            copy->_objects[index] = [[self objectAtIndex:index] retain];
            copy->_count = index + 1;
        }
    }
    return copy;
}

// https://developer.apple.com/documentation/foundation/nsfastenumeration/countbyenumerating(with:objects:count:)
// through the primitive methods: the elements go into the caller's buffer, as many as it
// takes at a time, and `state` holds the index of the next one. The receiver has nothing
// that counts its mutations, so the pointer for them names a word of the state itself.
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    NSUInteger count = [self count], next = state->state, written = 0;
    while (written < length && next < count) {
        buffer[written++] = [self objectAtIndex:next++];
    }
    state->state = next;
    state->itemsPtr = buffer;
    state->mutationsPtr = &state->extra[0];
    return written;
}

// https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:), which an
// array answers as https://developer.apple.com/documentation/foundation/nsarray/isequal(to:)
// does once the other object is an array: the counts are the same and the objects at each
// index satisfy isEqual:. An object that is no array is not equal.
- (BOOL)isEqual:(id)object {
    if (object == self) {
        return YES;
    }
    if (object == nil || ![object isKindOfClass:[NSArray class]]) {
        return NO;
    }
    NSArray *other = object;
    NSUInteger count = [self count];
    if ([other count] != count) {
        return NO;
    }
    for (NSUInteger index = 0; index < count; index++) {
        if (![[self objectAtIndex:index] isEqual:[other objectAtIndex:index]]) {
            return NO;
        }
    }
    return YES;
}

// https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash
// Equal arrays have equal hashes; which number the simulator gives an array is not observed.
- (NSUInteger)hash {
    NASHI_UNIMPLEMENTED("NSArray.hash");
}

#pragma mark - A member the Swift standard library sends that the header does not declare yet

// https://developer.apple.com/documentation/foundation/nsarray/getobjects:range:
// The elements are written without being retained.
- (void)getObjects:(id *)objects range:(NSRange)range {
    if (!holds([self count], range)) {
        NASHI_UNIMPLEMENTED("NSArray.getObjects:range:");
    }
    for (NSUInteger offset = 0; offset < range.length; offset++) {
        objects[offset] = [self objectAtIndex:range.location + offset];
    }
}

@end

#pragma mark - NSMutableArray

@interface _NashiMutableObjectArray : NSMutableArray {
  @package
    NSUInteger _count;
    id *_objects;
}
@end

@implementation _NashiMutableObjectArray

- (NSUInteger)count {
    return _count;
}

- (id)objectAtIndex:(NSUInteger)index {
    if (index >= _count) {
        NASHI_UNIMPLEMENTED("NSArray.object(at:)");
    }
    return _objects[index];
}

- (void)dealloc {
    for (NSUInteger index = 0; index < _count; index++) {
        [_objects[index] release];
    }
    free(_objects);
    [super dealloc];
}

@end

@implementation NSMutableArray

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSMutableArray class]) {
        return [_NashiMutableObjectArray allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

- (instancetype)init {
    return [super init];
}

// Unimplemented, so it never reaches the initializer of the superclass.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)initWithCapacity:(NSUInteger)numItems {
    NASHI_UNIMPLEMENTED("NSMutableArray.init(capacity:)");
}
#pragma clang diagnostic pop

// https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash
// The class is the one CFMutableArray is bridged to without cost
// (https://developer.apple.com/documentation/corefoundation/cfmutablearray), and the hash of
// a CFArray is its count: swiftlang/swift-corelibs-foundation,
// Sources/CoreFoundation/CFArray.c (__CFArrayHash).
- (NSUInteger)hash {
    return [self count];
}

- (void)addObject:(id)anObject {
    NASHI_UNIMPLEMENTED("NSMutableArray.add(_:)");
}

- (void)insertObject:(id)anObject atIndex:(NSUInteger)index {
    NASHI_UNIMPLEMENTED("NSMutableArray.insert(_:at:)");
}

- (void)removeLastObject {
    NASHI_UNIMPLEMENTED("NSMutableArray.removeLastObject()");
}

- (void)removeObjectAtIndex:(NSUInteger)index {
    NASHI_UNIMPLEMENTED("NSMutableArray.removeObject(at:)");
}

- (void)replaceObjectAtIndex:(NSUInteger)index withObject:(id)anObject {
    NASHI_UNIMPLEMENTED("NSMutableArray.replaceObject(at:with:)");
}

@end
