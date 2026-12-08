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
#import "Collections.h"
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

// https://developer.apple.com/documentation/foundation/nsarray/description,
// https://developer.apple.com/documentation/foundation/nsarray/description(withlocale:) and
// https://developer.apple.com/documentation/foundation/nsarray/description(withlocale:indent:)
- (NSString *)description {
    return [self descriptionWithLocale:nil indent:0];
}

- (NSString *)descriptionWithLocale:(id)locale {
    return [self descriptionWithLocale:locale indent:0];
}

- (NSString *)descriptionWithLocale:(id)locale indent:(NSUInteger)level {
    return _NashiDescriptionOfArray(self, locale, level);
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

#pragma mark - What the other collections take from this file

NSArray *_NashiNewArray(const id *objects, NSUInteger count) {
    _NashiObjectArray *array = [[_NashiObjectArray alloc] init];
    if (count > 0) {
        if (count > SIZE_MAX / sizeof(id) || (array->_objects = malloc(count * sizeof(id))) == NULL) {
            abort();
        }
        for (NSUInteger index = 0; index < count; index++) {
            array->_objects[index] = [objects[index] retain];
        }
        array->_count = count;
    }
    return array;
}

// The number of buckets of a hash table and the number of entries it holds before it grows, by
// the index of its size: adapted from the two tables of CoreFoundation's hash tables
// (swiftlang/swift-corelibs-foundation at swift-6.4.3-RELEASE,
// Sources/CoreFoundation/CFBasicHash.c, __CFBasicHashTableSizes and
// __CFBasicHashTableCapacities), as far as a table in memory can reach. The oracle's dictionaries list their keys in the order of buckets of tables of 3, 7 and
// 13 buckets (docs/spec/Foundation/NSDictionary.md, A2, A3, T3, T9).
static const NSUInteger hashTableBuckets[] = {
    0, 3, 7, 13, 23, 41, 71, 127, 191, 251, 383, 631, 1087, 1723, 2803, 4523, 7351, 11959, 19447,
    31231, 50683, 81919, 132607, 214519, 346607, 561109, 907759, 1468927, 2376191, 3845119,
    6221311, 10066421, 16287743, 26354171, 42641881, 68996069, 111638519, 180634607, 292272623,
    472907251, 765180413UL, 1238087663UL, 2003267557UL, 3241355263UL, 5244622819UL,
};
static const NSUInteger hashTableCapacities[] = {
    0, 3, 6, 11, 19, 32, 52, 85, 118, 155, 237, 390, 672, 1065, 1732, 2795, 4543, 7391, 12019,
    19302, 31324, 50629, 81956, 132580, 214215, 346784, 561026, 907847, 1468567, 2376414,
    3844982, 6221390, 10066379, 16287773, 26354132, 42641916, 68996399, 111638327, 180634415,
    292272755, 472907503UL, 765180257UL, 1238087439UL, 2003267722UL, 3241355160UL,
};
enum { HashTableSizes = sizeof(hashTableBuckets) / sizeof(hashTableBuckets[0]) };

NSUInteger _NashiHashTableBuckets(NSUInteger index) {
    return hashTableBuckets[index];
}

NSUInteger _NashiHashTableCapacity(NSUInteger index) {
    return hashTableCapacities[index];
}

NSUInteger _NashiHashTableIndexHolding(NSUInteger count) {
    for (NSUInteger index = 0; index < HashTableSizes; index++) {
        if (count <= hashTableCapacities[index]) {
            return index;
        }
    }
    return NSNotFound;
}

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
