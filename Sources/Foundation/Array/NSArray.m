// SPDX-License-Identifier: Apache-2.0
// NSArray and NSMutableArray (https://developer.apple.com/documentation/foundation/nsarray,
// https://developer.apple.com/documentation/foundation/nsmutablearray), from the pages of their
// members and the answers of the oracle (docs/spec/Foundation/NSArray.md; the item names below
// are the memo's). The members that take Swift's types are Array.swift.
//
// Each class is the abstract head of a class cluster. Every member of the heads works through
// the primitive members, so a subclass that overrides those has the rest. Allocating either
// head itself gives an instance of its concrete class of this file, which keeps its elements,
// retained, in a C array.
//
// The answers the oracle gave where the pages say nothing: a search by equality sends
// `isEqual:` to the object searched for with each element as the argument, after a test of
// identity, and stops at the first match (G7, G8); a range or an index set that ends at the
// count is within the array (I3, W4, I14); a copy of an immutable array is the array itself and
// every other copy is a new array (Q6, C5); the hash is the count (Q4); an enumerator walks the
// array as it was when the enumerator was made (E9); removing the last object of an empty array
// does nothing (M7); assigning through the subscript at the count appends (M25).
//
// Where the pages, or the oracle's process ending, say a member raises (an index or a range
// beyond the end, an index set that reaches beyond it, counts that disagree, a negative
// capacity, a primitive member no subclass overrides), the member is unimplemented: there is no
// NSException yet.

#import <Foundation/NSArray.h>
#import <Foundation/NSEnumerator.h>
#import <Foundation/NSRange.h>
#import "../Bridge/Collections.h"
#import "../Root/NashiUnimplemented.h"
#include <objc/message.h>
#include <objc/runtime.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

static BOOL holds(NSUInteger count, NSRange range) {
    return range.location <= count && range.length <= count - range.location;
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

// The elements of `range` of `array`, each retained, in a buffer the caller frees with
// `releaseObjects`.
static id *objectsIn(NSArray *array, NSRange range) {
    id *objects = allocated(range.length, sizeof(id));
    for (NSUInteger offset = 0; offset < range.length; offset++) {
        objects[offset] = [[array objectAtIndex:range.location + offset] retain];
    }
    return objects;
}

static void releaseObjects(id *objects, NSUInteger count) {
    for (NSUInteger index = 0; index < count; index++) {
        [objects[index] release];
    }
    free(objects);
}

// Whether a search by equality matches `element`: the very object, or one that the object
// searched for finds equal (G7, G8).
static BOOL matches(id searched, id element) {
    return element == searched || [searched isEqual:element];
}

// A stable merge sort of `objects`: an object goes before one that precedes it only when
// `compare` answers that the two are in descending order.
typedef NSInteger (*Compare)(id one, id other, void *context);

static void sortObjects(id *objects, NSUInteger count, Compare compare, void *context) {
    id *spare = allocated(count, sizeof(id)), *from = objects, *to = spare;
    for (NSUInteger width = 1; width < count; width *= 2) {
        for (NSUInteger start = 0; start < count; start += 2 * width) {
            NSUInteger middle = start + width < count ? start + width : count;
            NSUInteger end = middle + width < count ? middle + width : count;
            NSUInteger left = start, right = middle, out = start;
            while (left < middle && right < end) {
                to[out++] = compare(from[left], from[right], context) > 0 ? from[right++] : from[left++];
            }
            while (left < middle) {
                to[out++] = from[left++];
            }
            while (right < end) {
                to[out++] = from[right++];
            }
        }
        id *swap = from;
        from = to;
        to = swap;
    }
    if (from != objects && count > 0) {
        memcpy(objects, from, count * sizeof(id));
    }
    free(spare);
}

// D46: the selector is sent to one element with the other as its argument.
static NSInteger compareBySelector(id one, id other, void *context) {
    SEL selector = (SEL)context;
    return ((NSInteger (*)(id, SEL, id))(void *)objc_msgSend)(one, selector, other);
}

#pragma mark - The concrete classes

@interface _NashiObjectArray : NSArray {
  @package
    NSUInteger _count;
    id *_objects;
}
@end

@implementation _NashiObjectArray

- (instancetype)initWithObjects:(const id *)objects count:(NSUInteger)cnt {
    self = [super init];
    if (cnt > 0) {
        if (cnt > SIZE_MAX / sizeof(id)) {
            abort();
        }
        _objects = allocated(cnt, sizeof(id));
        for (NSUInteger index = 0; index < cnt; index++) {
            if (objects[index] == nil) {
                NASHI_UNIMPLEMENTED("NSArray.init(objects:count:)");
            }
            _objects[index] = [objects[index] retain];
            _count = index + 1;
        }
    }
    return self;
}

- (instancetype)initWithNashiContents:(id)contents {
    [self release];
    return [contents retain];
}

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
    releaseObjects(_objects, _count);
    [super dealloc];
}

@end

// Derived arrays take ownership of their retained element buffer (T9).
@interface _NashiTransferredArray : _NashiObjectArray
- (instancetype)initTakingObjects:(id *)objects count:(NSUInteger)count;
@end

@implementation _NashiTransferredArray
- (instancetype)initTakingObjects:(id *)objects count:(NSUInteger)count {
    self = [super init];
    _objects = objects;
    _count = count;
    return self;
}
@end

@interface _NashiMutableObjectArray : NSMutableArray {
  @package
    NSUInteger _count;
    NSUInteger _capacity;
    id *_objects;
    unsigned long _mutations;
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

// Room for one more element; the storage doubles when it is full.
- (void)makeRoom {
    if (_count < _capacity) {
        return;
    }
    NSUInteger capacity = _capacity == 0 ? 4 : _capacity * 2;
    if (capacity < _capacity || capacity > SIZE_MAX / sizeof(id) || (_objects = realloc(_objects, capacity * sizeof(id))) == NULL) {
        abort();
    }
    _capacity = capacity;
}

// Stores an element its caller has already retained at an index already checked against _count.
- (void)storeRetainedObject:(id)anObject atIndex:(NSUInteger)index {
    [self makeRoom];
    memmove(&_objects[index + 1], &_objects[index], (_count - index) * sizeof(id));
    _objects[index] = anObject;
    _count++;
    _mutations++;
}

// The new element is retained before the bounds are read and the storage is touched, so that
// what its retain runs finds the array whole and its count current.
- (void)insertObject:(id)anObject atIndex:(NSUInteger)index {
    [anObject retain];
    if (anObject == nil || index > _count) {
        NASHI_UNIMPLEMENTED("NSMutableArray.insert(_:at:)");
    }
    [self storeRetainedObject:anObject atIndex:index];
}

// Retained first for the same reason as in insertObject:atIndex:; the end is read after it.
- (void)addObject:(id)anObject {
    if (anObject == nil) {
        NASHI_UNIMPLEMENTED("NSMutableArray.add(_:)");
    }
    [anObject retain];
    [self storeRetainedObject:anObject atIndex:_count];
}

// The element leaves the storage before it is released, so that what its release runs finds
// the array already changed.
- (void)removeObjectAtIndex:(NSUInteger)index {
    if (index >= _count) {
        NASHI_UNIMPLEMENTED("NSMutableArray.removeObject(at:)");
    }
    id removed = _objects[index];
    memmove(&_objects[index], &_objects[index + 1], (_count - index - 1) * sizeof(id));
    _count--;
    _mutations++;
    [removed release];
}

- (void)removeLastObject {
    if (_count > 0) {
        [self removeObjectAtIndex:_count - 1];
    }
}

// Retained first for the same reason as in insertObject:atIndex:.
- (void)replaceObjectAtIndex:(NSUInteger)index withObject:(id)anObject {
    [anObject retain];
    if (anObject == nil || index >= _count) {
        NASHI_UNIMPLEMENTED("NSMutableArray.replaceObject(at:with:)");
    }
    id replaced = _objects[index];
    _objects[index] = anObject;
    _mutations++;
    [replaced release];
}

- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id *)buffer count:(NSUInteger)length {
    if (state->state != 0) {
        return 0;
    }
    state->state = 1;
    state->itemsPtr = _objects;
    state->mutationsPtr = &_mutations;
    return _count;
}

- (void)dealloc {
    releaseObjects(_objects, _count);
    [super dealloc];
}

@end

// The elements of a copy of an array taken when the enumerator is made (E9), from the first up
// or from the last down. An exhausted enumerator lets its copy go and stays exhausted (D35).
@interface _NashiArrayEnumerator : NSEnumerator {
    NSArray *_array;
    NSUInteger _next;
    BOOL _reverse;
}
- (instancetype)initWithArray:(NSArray *)array reverse:(BOOL)reverse;
@end

@implementation _NashiArrayEnumerator

- (instancetype)initWithArray:(NSArray *)array reverse:(BOOL)reverse {
    self = [super init];
    _array = [array copyWithZone:NULL];
    _reverse = reverse;
    return self;
}

- (id)nextObject {
    NSUInteger count = [_array count];
    if (_array == nil || _next == count) {
        [_array release];
        _array = nil;
        return nil;
    }
    NSUInteger index = _reverse ? count - 1 - _next : _next;
    _next++;
    return [_array objectAtIndex:index];
}

- (void)dealloc {
    [_array release];
    [super dealloc];
}

@end

// An immutable array of the objects, autoreleased.
static NSArray *newArrayOf(id *objects, NSUInteger count) {
    return [[[_NashiObjectArray alloc] initWithObjects:objects count:count] autorelease];
}

static NSArray *arrayTakingObjects(id *objects, NSUInteger count) {
    if (count == 0) {
        free(objects);
        return newArrayOf(NULL, 0);
    }
    for (NSUInteger index = 0; index < count; index++) {
        if (objects[index] == nil) {
            NASHI_UNIMPLEMENTED("NSArray.init(objects:count:)");
        }
    }
    return [[[_NashiTransferredArray alloc] initTakingObjects:objects count:count] autorelease];
}

#pragma mark - NSArray

@interface NSArray (NashiStandardLibrary)
- (void)getObjects:(id *)objects range:(NSRange)range;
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

- (instancetype)initWithNashiContents:(id)contents {
    return [self initWithArray:contents];
}

// A subclass that has elements of its own overrides this initializer (D4).
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)initWithObjects:(const id *)objects count:(NSUInteger)cnt {
    NASHI_UNIMPLEMENTED("NSArray.init(objects:count:)");
}
#pragma clang diagnostic pop

- (NSUInteger)count {
    NASHI_UNIMPLEMENTED("NSArray.count");
}

- (id)objectAtIndex:(NSUInteger)index {
    NASHI_UNIMPLEMENTED("NSArray.object(at:)");
}

#pragma mark Creating

- (instancetype)initWithObject:(id)anObject {
    return [self initWithObjects:&anObject count:1];
}

- (instancetype)initWithArray:(NSArray *)array {
    return [self initWithArray:array copyItems:NO];
}

// D11: with the flag each element is sent copyWithZone: and the copy is held instead.
- (instancetype)initWithArray:(NSArray *)array copyItems:(BOOL)flag {
    NSUInteger count = [array count];
    id *objects = allocated(count, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        id object = [array objectAtIndex:index];
        objects[index] = flag ? [object copyWithZone:NULL] : [object retain];
    }
    self = [self initWithObjects:objects count:count];
    releaseObjects(objects, count);
    return self;
}

#pragma mark Copying

- (id)copyWithZone:(NSZone *)zone {
    return [[NSArray alloc] initWithArray:self];
}

- (id)mutableCopyWithZone:(NSZone *)zone {
    return [[NSMutableArray alloc] initWithArray:self];
}

#pragma mark Reading

- (BOOL)containsObject:(id)anObject {
    return [self indexOfObject:anObject] != (NSUInteger)NSNotFound;
}

- (id)firstObject {
    return [self count] > 0 ? [self objectAtIndex:0] : nil;
}

- (id)lastObject {
    NSUInteger count = [self count];
    return count > 0 ? [self objectAtIndex:count - 1] : nil;
}

- (id)objectAtIndexedSubscript:(NSUInteger)idx {
    return [self objectAtIndex:idx];
}

// https://developer.apple.com/documentation/foundation/nsarray/getobjects:range:, which the
// Swift standard library sends: the elements are written without being retained.
- (void)getObjects:(id *)objects range:(NSRange)range {
    if (!holds([self count], range)) {
        NASHI_UNIMPLEMENTED("NSArray.getObjects:range:");
    }
    for (NSUInteger offset = 0; offset < range.length; offset++) {
        objects[offset] = [self objectAtIndex:range.location + offset];
    }
}

- (NSEnumerator *)objectEnumerator {
    return [[[_NashiArrayEnumerator alloc] initWithArray:self reverse:NO] autorelease];
}

- (NSEnumerator *)reverseObjectEnumerator {
    return [[[_NashiArrayEnumerator alloc] initWithArray:self reverse:YES] autorelease];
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

#pragma mark Finding

- (NSUInteger)indexOfObject:(id)anObject {
    return [self indexOfObject:anObject inRange:(NSRange){0, [self count]}];
}

- (NSUInteger)indexOfObject:(id)anObject inRange:(NSRange)range {
    if (!holds([self count], range)) {
        NASHI_UNIMPLEMENTED("NSArray.index(of:in:)");
    }
    for (NSUInteger index = range.location; index < range.location + range.length; index++) {
        if (matches(anObject, [self objectAtIndex:index])) {
            return index;
        }
    }
    return NSNotFound;
}

- (NSUInteger)indexOfObjectIdenticalTo:(id)anObject {
    return [self indexOfObjectIdenticalTo:anObject inRange:(NSRange){0, [self count]}];
}

- (NSUInteger)indexOfObjectIdenticalTo:(id)anObject inRange:(NSRange)range {
    if (!holds([self count], range)) {
        NASHI_UNIMPLEMENTED("NSArray.indexOfObjectIdentical(to:in:)");
    }
    for (NSUInteger index = range.location; index < range.location + range.length; index++) {
        if ([self objectAtIndex:index] == anObject) {
            return index;
        }
    }
    return NSNotFound;
}

#pragma mark Comparing

// D38: the receiver's element, found in the other array by its search by equality.
- (id)firstObjectCommonWithArray:(NSArray *)otherArray {
    NSUInteger count = [self count];
    for (NSUInteger index = 0; index < count; index++) {
        id object = [self objectAtIndex:index];
        if ([otherArray containsObject:object]) {
            return object;
        }
    }
    return nil;
}

// D37: the same count, and the objects at each index equal.
- (BOOL)isEqualToArray:(NSArray *)otherArray {
    if (otherArray == self) {
        return YES;
    }
    NSUInteger count = [self count];
    if ([otherArray count] != count) {
        return NO;
    }
    for (NSUInteger index = 0; index < count; index++) {
        id mine = [self objectAtIndex:index], theirs = [otherArray objectAtIndex:index];
        if (mine != theirs && ![mine isEqual:theirs]) {
            return NO;
        }
    }
    return YES;
}

// https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:): an object
// that is no array is not equal.
- (BOOL)isEqual:(id)object {
    if (object == self) {
        return YES;
    }
    if (object == nil || ![object isKindOfClass:[NSArray class]]) {
        return NO;
    }
    return [self isEqualToArray:object];
}

// https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash: the count, as the
// oracle answered (Q4). The class is the one CFArray is bridged to without cost
// (https://developer.apple.com/documentation/corefoundation/cfarray), and the hash of a CFArray
// is its count: swiftlang/swift-corelibs-foundation, Sources/CoreFoundation/CFArray.c
// (__CFArrayHash).
- (NSUInteger)hash {
    return [self count];
}

#pragma mark Deriving

- (NSArray *)arrayByAddingObject:(id)anObject {
    if (anObject == nil) {
        NASHI_UNIMPLEMENTED("NSArray.init(objects:count:)");
    }
    NSUInteger count = [self count];
    if (count >= SIZE_MAX / sizeof(id)) {
        abort();
    }
    id *objects = objectsIn(self, (NSRange){0, count});
    objects = realloc(objects, (count + 1) * sizeof(id));
    if (objects == NULL) {
        abort();
    }
    objects[count] = [anObject retain];
    return arrayTakingObjects(objects, count + 1);
}

- (NSArray *)arrayByAddingObjectsFromArray:(NSArray *)otherArray {
    NSUInteger count = [self count], otherCount = [otherArray count];
    if (count + otherCount < count) {
        abort();
    }
    id *objects = allocated(count + otherCount, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        objects[index] = [[self objectAtIndex:index] retain];
    }
    for (NSUInteger index = 0; index < otherCount; index++) {
        objects[count + index] = [[otherArray objectAtIndex:index] retain];
    }
    return arrayTakingObjects(objects, count + otherCount);
}

- (NSArray *)subarrayWithRange:(NSRange)range {
    if (!holds([self count], range)) {
        NASHI_UNIMPLEMENTED("NSArray.subarray(with:)");
    }
    id *objects = objectsIn(self, range);
    return arrayTakingObjects(objects, range.length);
}

#pragma mark Sorting

- (NSArray *)sortedArrayUsingSelector:(SEL)comparator {
    NSUInteger count = [self count];
    id *objects = objectsIn(self, (NSRange){0, count});
    sortObjects(objects, count, compareBySelector, (void *)comparator);
    NSArray *array = newArrayOf(objects, count);
    releaseObjects(objects, count);
    return array;
}

#pragma mark Describing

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

extern NSString *_NashiArrayDebugDescription(NSArray *array, const char *name);

// T9: the concrete storage family appears in the debug text.
- (NSString *)debugDescription {
    Class cls = object_getClass(self);
    const char *name = class_getName(cls);
    if (cls == [_NashiObjectArray class]) {
        NSUInteger count = [self count];
        name = count == 0 ? "__NSArray0" : count == 1 ? "__NSSingleObjectArrayI" : "__NSArrayI";
    } else if (cls == [_NashiTransferredArray class]) {
        name = "__NSArrayI_Transfer";
    } else if (cls == [_NashiMutableObjectArray class]) {
        name = "__NSArrayM";
    }
    return _NashiArrayDebugDescription(self, name);
}

#pragma mark Key-value coding

// The value of the root class's key-value coding for `key` (D16 of
// docs/spec/Foundation/NSDictionary.md for the form of a key that starts with "@").
static id rootValue(id object, NSString *key) {
    Class root = class_getSuperclass([NSArray class]);
    if (!class_respondsToSelector(root, @selector(valueForKey:))) {
        NASHI_UNIMPLEMENTED("NSObject.value(forKey:)");
    }
    struct objc_super parent = {object, root};
    return ((id (*)(struct objc_super *, SEL, id))(void *)objc_msgSendSuper)(&parent, @selector(valueForKey:), key);
}

// D52: what each element answers for the key, NSNull in the place of nil. A key that starts with
// "@" is the key of the rest for the receiver itself (V2).
- (id)valueForKey:(NSString *)key {
    NSUInteger length = [key length];
    if (length > 0 && [key characterAtIndex:0] == '@') {
        unichar *units = allocated(length - 1, sizeof(unichar));
        [key getCharacters:units range:(NSRange){1, length - 1}];
        NSString *rest = [[NSString alloc] initWithCharacters:units length:length - 1];
        free(units);
        id value = rootValue(self, rest);
        [rest release];
        return value;
    }
    NSUInteger count = [self count];
    id *values = allocated(count, sizeof(id));
    for (NSUInteger index = 0; index < count; index++) {
        id element = [self objectAtIndex:index];
        if (![element respondsToSelector:@selector(valueForKey:)]) {
            NASHI_UNIMPLEMENTED("NSObject.value(forKey:)");
        }
        id value = [element valueForKey:key];
        if (value == nil) {
            Class null = objc_getClass("NSNull");
            if (null == Nil) {
                NASHI_UNIMPLEMENTED("NSNull");
            }
            value = ((id (*)(Class, SEL))(void *)objc_msgSend)(null, sel_registerName("null"));
        }
        values[index] = [value retain];
    }
    NSArray *array = newArrayOf(values, count);
    releaseObjects(values, count);
    return array;
}

- (void)setValue:(id)value forKey:(NSString *)key {
    NSUInteger count = [self count];
    id *elements = objectsIn(self, (NSRange){0, count});
    for (NSUInteger index = 0; index < count; index++) {
        if (![elements[index] respondsToSelector:@selector(setValue:forKey:)]) {
            NASHI_UNIMPLEMENTED("NSObject.setValue(_:forKey:)");
        }
        [elements[index] setValue:value forKey:key];
    }
    releaseObjects(elements, count);
}

@end

#pragma mark - What the other collections take from this file

NSArray *_NashiNewArray(const id *objects, NSUInteger count) {
    return [[_NashiObjectArray alloc] initWithObjects:objects count:count];
}

#pragma mark - NSMutableArray

@implementation NSMutableArray

+ (BOOL)supportsSecureCoding { return YES; }

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSMutableArray class]) {
        return [_NashiMutableObjectArray allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

- (instancetype)init {
    return [super init];
}

// D15: the capacity is only where the array starts; a negative one ended the oracle's process
// (C11).
- (instancetype)initWithCapacity:(NSUInteger)numItems {
    if (numItems > (NSUInteger)NSIntegerMax) {
        NASHI_UNIMPLEMENTED("NSMutableArray.init(capacity:)");
    }
    return [super init];
}

// Through the primitive members, so that a subclass that overrides them has it.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)initWithObjects:(const id *)objects count:(NSUInteger)cnt {
    self = [self initWithCapacity:cnt];
    for (NSUInteger index = 0; index < cnt; index++) {
        if (objects[index] == nil) {
            NASHI_UNIMPLEMENTED("NSMutableArray.init(objects:count:)");
        }
        [self addObject:objects[index]];
    }
    return self;
}
#pragma clang diagnostic pop

#pragma mark The primitive members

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

#pragma mark Adding and removing

- (void)addObjectsFromArray:(NSArray *)otherArray {
    NSUInteger count = [otherArray count];
    id *objects = objectsIn(otherArray, (NSRange){0, count});
    for (NSUInteger index = 0; index < count; index++) {
        [self addObject:objects[index]];
    }
    releaseObjects(objects, count);
}

- (void)removeAllObjects {
    while ([self count] > 0) {
        [self removeLastObject];
    }
}

- (void)removeObject:(id)anObject {
    [self removeObject:anObject inRange:(NSRange){0, [self count]}];
}

// D58: every element of the range that equals the object, from the last down.
- (void)removeObject:(id)anObject inRange:(NSRange)range {
    if (!holds([self count], range)) {
        NASHI_UNIMPLEMENTED("NSMutableArray.remove(_:in:)");
    }
    [anObject retain];
    for (NSUInteger index = range.location + range.length; index > range.location; index--) {
        if (matches(anObject, [self objectAtIndex:index - 1])) {
            [self removeObjectAtIndex:index - 1];
        }
    }
    [anObject release];
}

- (void)removeObjectIdenticalTo:(id)anObject {
    [self removeObjectIdenticalTo:anObject inRange:(NSRange){0, [self count]}];
}

- (void)removeObjectIdenticalTo:(id)anObject inRange:(NSRange)range {
    if (!holds([self count], range)) {
        NASHI_UNIMPLEMENTED("NSMutableArray.removeObject(identicalTo:in:)");
    }
    [anObject retain];
    for (NSUInteger index = range.location + range.length; index > range.location; index--) {
        if ([self objectAtIndex:index - 1] == anObject) {
            [self removeObjectAtIndex:index - 1];
        }
    }
    [anObject release];
}

// D63: as removeObject: for each object of the other array, which may be the receiver.
- (void)removeObjectsInArray:(NSArray *)otherArray {
    NSUInteger count = [otherArray count];
    id *objects = objectsIn(otherArray, (NSRange){0, count});
    for (NSUInteger index = 0; index < count; index++) {
        [self removeObject:objects[index]];
    }
    releaseObjects(objects, count);
}

- (void)removeObjectsInRange:(NSRange)range {
    if (!holds([self count], range)) {
        NASHI_UNIMPLEMENTED("NSMutableArray.removeObjects(in:)");
    }
    for (NSUInteger index = range.location + range.length; index > range.location; index--) {
        [self removeObjectAtIndex:index - 1];
    }
}

#pragma mark Replacing

// D66: the elements of the range give way to the objects of the other range; the two lengths
// need not agree. The other array may be the receiver: its objects are taken first.
- (void)replaceObjectsInRange:(NSRange)range withObjectsFromArray:(NSArray *)otherArray range:(NSRange)otherRange {
    if (!holds([self count], range) || !holds([otherArray count], otherRange)) {
        NASHI_UNIMPLEMENTED("NSMutableArray.replaceObjects(in:withObjectsFrom:range:)");
    }
    id *objects = objectsIn(otherArray, otherRange);
    NSUInteger common = range.length < otherRange.length ? range.length : otherRange.length;
    for (NSUInteger offset = 0; offset < common; offset++) {
        [self replaceObjectAtIndex:range.location + offset withObject:objects[offset]];
    }
    for (NSUInteger offset = range.length; offset > common; offset--) {
        [self removeObjectAtIndex:range.location + offset - 1];
    }
    for (NSUInteger offset = common; offset < otherRange.length; offset++) {
        [self insertObject:objects[offset] atIndex:range.location + offset];
    }
    releaseObjects(objects, otherRange.length);
}

- (void)replaceObjectsInRange:(NSRange)range withObjectsFromArray:(NSArray *)otherArray {
    [self replaceObjectsInRange:range withObjectsFromArray:otherArray range:(NSRange){0, [otherArray count]}];
}

- (void)setArray:(NSArray *)otherArray {
    [self replaceObjectsInRange:(NSRange){0, [self count]} withObjectsFromArray:otherArray];
}

// Both indexes must lie in the array (M24).
- (void)exchangeObjectAtIndex:(NSUInteger)idx1 withObjectAtIndex:(NSUInteger)idx2 {
    NSUInteger count = [self count];
    if (idx1 >= count || idx2 >= count) {
        NASHI_UNIMPLEMENTED("NSMutableArray.exchangeObject(at:withObjectAt:)");
    }
    id one = [[self objectAtIndex:idx1] retain], other = [[self objectAtIndex:idx2] retain];
    [self replaceObjectAtIndex:idx1 withObject:other];
    [self replaceObjectAtIndex:idx2 withObject:one];
    [one release];
    [other release];
}

// D6: as replaceObjectAtIndex:withObject:; at the count the object is added (M25).
- (void)setObject:(id)obj atIndexedSubscript:(NSUInteger)idx {
    if (idx == [self count]) {
        [self addObject:obj];
    } else {
        [self replaceObjectAtIndex:idx withObject:obj];
    }
}

#pragma mark Sorting

- (void)sortUsingSelector:(SEL)comparator {
    [self setArray:[self sortedArrayUsingSelector:comparator]];
}

@end
