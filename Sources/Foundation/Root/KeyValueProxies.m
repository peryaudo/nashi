// SPDX-License-Identifier: Apache-2.0
// Live relationship views, docs/spec/Foundation/KVC.md G2–G3 and M0.
// The collection classes implement the rest in terms of these primitives.

#import <Foundation/NSKeyValueCoding.h>
#import "NashiUnimplemented.h"
#import "KeyValueObservingInternal.h"
#import <objc/message.h>
#import <objc/runtime.h>

extern Ivar _NashiKeyInstanceVariable(Class, const char *);
extern void _NashiSetKeyObjectIvar(id, Ivar, id);
extern id _NashiCreateMutableOrderedSet(void);

@interface NSIndexSet : NSObject
- (instancetype)initWithIndex:(NSUInteger)index;
@end

NSIndexSet *_NashiKVOIndex(NSUInteger index) {
    return [[[NSIndexSet alloc] initWithIndex:index] autorelease];
}

static SEL accessor(id owner, NSString *key, const char *prefix, const char *suffix) {
    SEL sel = _NashiKeySelector(key, prefix, YES, suffix);
    return [owner respondsToSelector:sel] ? sel : NULL;
}

@interface _NashiKeyArray : NSArray {
@public
    id owner;
    SEL count, objectAt, objectsAt;
}
@end

@implementation _NashiKeyArray
- (void)dealloc {
    [owner release];
    [super dealloc];
}
- (NSUInteger)count {
    return ((NSUInteger (*)(id, SEL))objc_msgSend)(owner, count);
}
- (id)objectAtIndex:(NSUInteger)index {
    if (objectAt) return ((id (*)(id, SEL, NSUInteger))objc_msgSend)(owner, objectAt, index);
    NSArray *objects = ((id (*)(id, SEL, id))objc_msgSend)(owner, objectsAt, _NashiKVOIndex(index));
    return [objects objectAtIndex:0];
}
@end

// M6. Ordered-set lookup uses the indexed relationship's lookup accessor.
NSUInteger _NashiOrderedRelationshipIndex(NSArray *relationship, NSString *key, id object) {
    if (object_getClass(relationship) == [_NashiKeyArray class]) {
        _NashiKeyArray *array = (_NashiKeyArray *)relationship;
        SEL lookup = accessor(array->owner, key, "indexIn", "OfObject:");
        if (!lookup) NASHI_UNIMPLEMENTED("NSObject.mutableOrderedSetValue(forKey:)");
        return ((NSUInteger (*)(id, SEL, id))objc_msgSend)(array->owner, lookup, object);
    }
    return [relationship indexOfObject:object];
}

@interface _NashiKeySet : NSSet {
@public
    id owner;
    SEL count, enumerator, member;
}
@end

@implementation _NashiKeySet
- (void)dealloc {
    [owner release];
    [super dealloc];
}
- (NSUInteger)count {
    return ((NSUInteger (*)(id, SEL))objc_msgSend)(owner, count);
}
- (NSEnumerator *)objectEnumerator {
    return ((id (*)(id, SEL))objc_msgSend)(owner, enumerator);
}
- (id)member:(id)value {
    return ((id (*)(id, SEL, id))objc_msgSend)(owner, member, value);
}
@end

id _NashiRelationship(id owner, NSString *key) {
    SEL count = accessor(owner, key, "countOf", "");
    if (!count) return nil;
    SEL objectAt = accessor(owner, key, "objectIn", "AtIndex:");
    SEL objectsAt = _NashiKeySelector(key, "", NO, "AtIndexes:");
    if (objectAt || [owner respondsToSelector:objectsAt]) {
        _NashiKeyArray *array = [[_NashiKeyArray alloc] init];
        array->owner = [owner retain];
        array->count = count;
        array->objectAt = objectAt;
        array->objectsAt = objectsAt;
        return [array autorelease];
    }
    SEL enumerator = accessor(owner, key, "enumeratorOf", "");
    SEL member = accessor(owner, key, "memberOf", ":");
    if (!enumerator || !member) return nil;
    _NashiKeySet *set = [[_NashiKeySet alloc] init];
    set->owner = [owner retain];
    set->count = count;
    set->enumerator = enumerator;
    set->member = member;
    return [set autorelease];
}

// M0. A setter takes a replacement. Only the two relationship ivar
// spellings allow mutation in place, even if a getter also exists.
static id mutationTarget(id owner, NSString *key, SEL *setter, Ivar *storage, NSUInteger *appendIndex, const char *api) {
    *setter = accessor(owner, key, "set", ":");
    *storage = NULL;
    Class cls = object_getClass(owner);
    if (!*setter && [cls accessInstanceVariablesDirectly]) {
        const char *prefixes[] = { "_", "" };
        for (NSUInteger i = 0; i < sizeof(prefixes) / sizeof(prefixes[0]); i++) {
            SEL name = _NashiKeySelector(key, prefixes[i], NO, "");
            Ivar ivar = _NashiKeyInstanceVariable(cls, sel_getName(name));
            const char *type = ivar ? ivar_getTypeEncoding(ivar) : NULL;
            if (!type || !*type) continue;
            if (*type != '@') NASHI_UNIMPLEMENTED(api);
            *storage = ivar;
            return [object_getIvar(owner, ivar) retain];
        }
    }
    if (!*setter) *setter = @selector(setValue:forUndefinedKey:);
    // Ordered-set append resolves its insertion index before copying the relationship.
    if (appendIndex) {
        id current = [owner valueForKey:key];
        if (!current) NASHI_UNIMPLEMENTED(api);
        *appendIndex = [current count];
    }
    // M4. Even an undefined-key setter needs a readable relationship.
    id target = [owner valueForKey:key];
    if (!target) NASHI_UNIMPLEMENTED(api);
    return [target mutableCopy];
}

static void finishMutation(id owner, NSString *key, SEL setter, id target) {
    if (setter == @selector(setValue:forUndefinedKey:)) [owner setValue:target forUndefinedKey:key];
    else if (setter) ((void (*)(id, SEL, id))objc_msgSend)(owner, setter, target);
    [target release];
}

// Arrays and ordered sets have the same indexed mutation methods. Use them
// only when both insertion and removal are available.
static void editRelationship(id owner, NSString *key, NSUInteger index, id object, _Bool replace, _Bool atEnd, _Bool ordered, const char *api) {
    SEL insert = accessor(owner, key, "insertObject:in", "AtIndex:");
    SEL remove = accessor(owner, key, "removeObjectFrom", "AtIndex:");
    SEL insertMany = accessor(owner, key, "insert", ":atIndexes:");
    SEL removeMany = accessor(owner, key, "remove", "AtIndexes:");
    if (!(insert || insertMany) || !(remove || removeMany)) {
        SEL setter;
        Ivar storage;
        NSUInteger *appendIndex = ordered && atEnd ? &index : NULL;
        id target = mutationTarget(owner, key, &setter, &storage, appendIndex, api);
        BOOL initializeStorage = storage && !target && object && !replace;
        if (initializeStorage) {
            target = ordered ? _NashiCreateMutableOrderedSet() : [[NSMutableArray alloc] init];
        }
        if (!target) NASHI_UNIMPLEMENTED(api);
        if (atEnd && object) {
            if (appendIndex && setter) [target insertObject:object atIndex:index];
            else [target addObject:object];
        } else if (atEnd) {
            if (!setter && ![target count]) NASHI_UNIMPLEMENTED("NSMutableArray.removeLastObject()");
            [target removeLastObject];
        } else if (!object) [target removeObjectAtIndex:index];
        else if (replace) [target replaceObjectAtIndex:index withObject:object];
        else [target insertObject:object atIndex:index];
        if (initializeStorage) _NashiSetKeyObjectIvar(owner, storage, target);
        finishMutation(owner, key, setter, target);
        return;
    }
    if (atEnd) {
        index = [[owner valueForKey:key] count];
        if (!object) {
            if (!index) NASHI_UNIMPLEMENTED("NSMutableArray.removeLastObject()");
            --index;
        }
    }
    if (replace) {
        SEL change = accessor(owner, key, "replaceObjectIn", "AtIndex:withObject:");
        if (change) {
            ((void (*)(id, SEL, NSUInteger, id))objc_msgSend)(owner, change, index, object);
            return;
        }
    }
    if (!object || replace) {
        if (remove) ((void (*)(id, SEL, NSUInteger))objc_msgSend)(owner, remove, index);
        else ((void (*)(id, SEL, id))objc_msgSend)(owner, removeMany, _NashiKVOIndex(index));
    }
    if (object) {
        if (insert) ((void (*)(id, SEL, id, NSUInteger))objc_msgSend)(owner, insert, object, index);
        else {
            NSArray *objects = [[[NSArray alloc] initWithObject:object] autorelease];
            ((void (*)(id, SEL, id, id))objc_msgSend)(owner, insertMany, objects, _NashiKVOIndex(index));
        }
    }
}

void _NashiEditRelationship(id owner, NSString *key, NSUInteger index, id object, _Bool replace, _Bool atEnd, _Bool ordered, const char *api) {
    if (!_NashiKVOHasAutomatic(owner, key)) {
        editRelationship(owner, key, index, object, replace, atEnd, ordered, api);
        return;
    }
    NSUInteger changed = index;
    if (atEnd) {
        changed = [[owner valueForKey:key] count];
        if (!object && changed) --changed;
    }
    NSKeyValueChange kind = replace ? NSKeyValueChangeReplacement :
        object ? NSKeyValueChangeInsertion : NSKeyValueChangeRemoval;
    BOOL notify = _NashiKVOBeginAutomatic(owner, key, kind, _NashiKVOIndex(changed), 0, nil);
    if (notify) _NashiKVOSuppress(owner, key, YES);
    editRelationship(owner, key, index, object, replace, atEnd, ordered, api);
    if (notify) {
        _NashiKVOSuppress(owner, key, NO);
        _NashiKVOEnd(owner, key);
    }
}

@interface _NashiMutableKeyArray : NSMutableArray {
@public
    id owner;
    NSString *key;
}
@end

@implementation _NashiMutableKeyArray
- (void)dealloc {
    [owner release];
    [key release];
    [super dealloc];
}
- (NSUInteger)count {
    return [[owner valueForKey:key] count];
}
- (id)objectAtIndex:(NSUInteger)index {
    return [[owner valueForKey:key] objectAtIndex:index];
}
- (void)addObject:(id)object {
    _NashiEditRelationship(owner, key, 0, object, NO, YES, NO, "NSObject.mutableArrayValue(forKey:)");
}
- (void)removeLastObject {
    _NashiEditRelationship(owner, key, 0, nil, NO, YES, NO, "NSObject.mutableArrayValue(forKey:)");
}
- (void)insertObject:(id)object atIndex:(NSUInteger)index {
    _NashiEditRelationship(owner, key, index, object, NO, NO, NO, "NSObject.mutableArrayValue(forKey:)");
}
- (void)removeObjectAtIndex:(NSUInteger)index {
    _NashiEditRelationship(owner, key, index, nil, NO, NO, NO, "NSObject.mutableArrayValue(forKey:)");
}
- (void)replaceObjectAtIndex:(NSUInteger)index withObject:(id)object {
    _NashiEditRelationship(owner, key, index, object, YES, NO, NO, "NSObject.mutableArrayValue(forKey:)");
}
@end

id _NashiMutableArray(id owner, NSString *key) {
    _NashiMutableKeyArray *array = [[_NashiMutableKeyArray alloc] init];
    array->owner = [owner retain];
    array->key = [key copy];
    return [array autorelease];
}

@interface _NashiMutableKeySet : NSMutableSet {
@public
    id owner;
    NSString *key;
}
@end

@implementation _NashiMutableKeySet
- (void)dealloc {
    [owner release];
    [key release];
    [super dealloc];
}
- (NSUInteger)count {
    return [[owner valueForKey:key] count];
}
- (NSEnumerator *)objectEnumerator {
    return [[owner valueForKey:key] objectEnumerator];
}
- (id)member:(id)object {
    return [[owner valueForKey:key] member:object];
}
- (void)addObject:(id)object {
    [self edit:object adding:YES];
}
- (void)removeObject:(id)object {
    [self edit:object adding:NO];
}
- (void)edit:(id)object adding:(BOOL)adding {
    if (!_NashiKVOHasAutomatic(owner, key)) {
        [self editStorage:object adding:adding];
        return;
    }
    NSSet *objects = [[[NSSet alloc] initWithObject:object] autorelease];
    BOOL notify = _NashiKVOBeginAutomatic(owner, key, NSKeyValueChangeSetting, nil,
        adding ? NSKeyValueUnionSetMutation : NSKeyValueMinusSetMutation, objects);
    if (notify) _NashiKVOSuppress(owner, key, YES);
    [self editStorage:object adding:adding];
    if (notify) {
        _NashiKVOSuppress(owner, key, NO);
        _NashiKVOEnd(owner, key);
    }
}
- (void)editStorage:(id)object adding:(BOOL)adding {
    SEL add = accessor(owner, key, "add", "Object:");
    SEL remove = accessor(owner, key, "remove", "Object:");
    SEL addMany = accessor(owner, key, "add", ":");
    SEL removeMany = accessor(owner, key, "remove", ":");
    if ((add || addMany) && (remove || removeMany)) {
        SEL one = adding ? add : remove;
        SEL many = adding ? addMany : removeMany;
        id argument = one ? object : [[[NSSet alloc] initWithObject:object] autorelease];
        ((void (*)(id, SEL, id))objc_msgSend)(owner, one ?: many, argument);
        return;
    }
    SEL setter;
    Ivar storage;
    const char *api = "NSObject.mutableSetValue(forKey:)";
    NSMutableSet *set = mutationTarget(owner, key, &setter, &storage, NULL, api);
    BOOL initializeSet = !set && adding;
    if (initializeSet) set = [[NSMutableSet alloc] init];
    if (!set) NASHI_UNIMPLEMENTED(api);
    if (adding) [set addObject:object];
    else [set removeObject:object];
    if (initializeSet) _NashiSetKeyObjectIvar(owner, storage, set);
    finishMutation(owner, key, setter, set);
}
@end

id _NashiMutableSet(id owner, NSString *key) {
    _NashiMutableKeySet *set = [[_NashiMutableKeySet alloc] init];
    set->owner = [owner retain];
    set->key = [key copy];
    return [set autorelease];
}
