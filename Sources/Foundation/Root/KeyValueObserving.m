// SPDX-License-Identifier: Apache-2.0
#import "KeyValueObservingInternal.h"
#import <objc/message.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern void _NashiKVOAdd(NSObject *, NSObject *, NSString *, NSUInteger, void *);
extern void _NashiKVORemove(NSObject *, NSObject *, NSString *, void *, _Bool);
extern void _NashiKVOBegin(NSObject *, NSString *, NSUInteger, NSIndexSet *, NSUInteger, NSSet *);
extern NSString *_NashiKVOAutomaticKey(NSObject *, SEL);
extern void *_NashiKVOGetInfo(NSObject *);
extern void _NashiKVOSetInfo(NSObject *, void *);

@implementation NSObject (NSKeyValueObserving)
- (void)observeValueForKeyPath:(NSString *)path ofObject:(id)object
                       change:(NSDictionary<NSKeyValueChangeKey, id> *)change context:(void *)context {
    fprintf(stderr, "NSInternalInconsistencyException: unhandled key-value observation\n");
    abort();
}
@end

@implementation NSObject (NSKeyValueObserverRegistration)
- (void)addObserver:(NSObject *)observer forKeyPath:(NSString *)path
            options:(NSKeyValueObservingOptions)options context:(void *)context {
    _NashiKVOAdd(self, observer, path, options, context);
}
- (void)removeObserver:(NSObject *)observer forKeyPath:(NSString *)path context:(void *)context {
    _NashiKVORemove(self, observer, path, context, YES);
}
- (void)removeObserver:(NSObject *)observer forKeyPath:(NSString *)path {
    _NashiKVORemove(self, observer, path, NULL, NO);
}
@end

@implementation NSObject (NSKeyValueObserverNotification)
- (void)willChangeValueForKey:(NSString *)key {
    _NashiKVOBegin(self, key, NSKeyValueChangeSetting, nil, 0, nil);
}
- (void)didChangeValueForKey:(NSString *)key {
    _NashiKVOEnd(self, key);
}
- (void)willChangeValueForKey:(NSString *)key withSetMutation:(NSKeyValueSetMutationKind)mutation
                usingObjects:(NSSet *)objects {
    _NashiKVOBegin(self, key, NSKeyValueChangeSetting, nil, mutation, objects);
}
- (void)didChangeValueForKey:(NSString *)key withSetMutation:(NSKeyValueSetMutationKind)mutation
               usingObjects:(NSSet *)objects {
    _NashiKVOEnd(self, key);
}
@end

@implementation NSObject (NSKeyValueObservingCustomization)
+ (NSSet<NSString *> *)keyPathsForValuesAffectingValueForKey:(NSString *)key {
    SEL selector = _NashiKeySelector(key, "keyPathsForValuesAffecting", YES, "");
    if ([self respondsToSelector:selector]) return ((id (*)(id, SEL))objc_msgSend)(self, selector);
    return [[[NSSet alloc] init] autorelease];
}
+ (BOOL)automaticallyNotifiesObserversForKey:(NSString *)key {
    SEL selector = _NashiKeySelector(key, "automaticallyNotifiesObserversOf", YES, "");
    return ![self respondsToSelector:selector] || ((BOOL (*)(id, SEL))objc_msgSend)(self, selector);
}
- (void *)observationInfo { return _NashiKVOGetInfo(self); }
- (void)setObservationInfo:(void *)info { _NashiKVOSetInfo(self, info); }
@end

extern Class _NashiKVOOriginalClass(NSObject *);

static Class originalClass(id object, SEL selector) {
    return _NashiKVOOriginalClass(object);
}

#define SETTER(name, type) \
static void name(NSObject *object, SEL selector, type value) { \
    Class original = originalClass(object, selector); \
    IMP implementation = class_getMethodImplementation(original, selector); \
    NSString *key = _NashiKVOAutomaticKey(object, selector); \
    BOOL notify = key && _NashiKVOHasAutomatic(object, key); \
    if (notify) [object willChangeValueForKey:key]; \
    ((void (*)(id, SEL, type))implementation)(object, selector, value); \
    if (notify) [object didChangeValueForKey:key]; \
}

SETTER(setObject, id)
SETTER(setChar, signed char)
SETTER(setUnsignedChar, unsigned char)
SETTER(setShort, short)
SETTER(setUnsignedShort, unsigned short)
SETTER(setInt, int)
SETTER(setUnsignedInt, unsigned int)
SETTER(setLong, long)
SETTER(setUnsignedLong, unsigned long)
SETTER(setLongLong, long long)
SETTER(setUnsignedLongLong, unsigned long long)
SETTER(setBool, _Bool)
SETTER(setFloat, float)
SETTER(setDouble, double)
SETTER(setPointer, void *)
typedef struct { double x, y; } DoublePair;
typedef struct { DoublePair origin, size; } DoubleRect;
SETTER(setRange, NSRange)
SETTER(setDoublePair, DoublePair)
SETTER(setDoubleRect, DoubleRect)

static IMP setterImplementation(Method method) {
    char *encoding = method_copyArgumentType(method, 2);
    if (!encoding) return NULL;
    IMP result = NULL;
    const char *type = encoding + strspn(encoding, "rnNoORV");
    switch (*type) {
#define CASE(code, setter) case code: result = (IMP)setter; break;
        CASE('@', setObject)
        CASE('c', setChar)
        CASE('C', setUnsignedChar)
        CASE('s', setShort)
        CASE('S', setUnsignedShort)
        CASE('i', setInt)
        CASE('I', setUnsignedInt)
        CASE('l', setLong)
        CASE('L', setUnsignedLong)
        CASE('q', setLongLong)
        CASE('Q', setUnsignedLongLong)
        CASE('B', setBool)
        CASE('f', setFloat)
        CASE('d', setDouble)
        case '*': case '^': case '#': case ':': result = (IMP)setPointer; break;
        case '{':
            if (!strcmp(type, @encode(NSRange)) || !strcmp(type, "{_NSRange=QQ}")) result = (IMP)setRange;
            else if (!strcmp(type, "{CGPoint=dd}") || !strcmp(type, "{CGSize=dd}")) result = (IMP)setDoublePair;
            else if (!strcmp(type, "{CGRect={CGPoint=dd}{CGSize=dd}}")) result = (IMP)setDoubleRect;
            break;
#undef CASE
    }
    free(encoding);
    return result;
}

Class _NashiKVOSubclass(Class original) {
    char name[80];
    snprintf(name, sizeof name, "_NashiKVONotifying_%p", (void *)original);
    Class subclass = objc_lookUpClass(name);
    if (!subclass) {
        subclass = objc_allocateClassPair(original, name, 0);
        if (!subclass) abort();
        class_addMethod(subclass, @selector(class), (IMP)originalClass, "#@:");
        objc_registerClassPair(subclass);
    }
    return subclass;
}

SEL _NashiKVOInstallSetter(Class original, Class subclass, NSString *key, _Bool underscored) {
    SEL selector = _NashiKeySelector(key, underscored ? "_set" : "set", YES, ":");
    Method method = class_getInstanceMethod(original, selector);
    if (!method || method_getNumberOfArguments(method) != 3) return NULL;
    IMP implementation = setterImplementation(method);
    if (!implementation) return NULL;
    class_addMethod(subclass, selector, implementation, method_getTypeEncoding(method));
    return selector;
}

extern NSIndexSet *_NashiKVOIndex(NSUInteger);

#define INDEXED_ACCESSOR(name, kind, parameters, arguments, indexSet) \
static void name(NSObject *object, SEL selector, parameters) { \
    IMP implementation = class_getMethodImplementation(originalClass(object, selector), selector); \
    NSString *key = _NashiKVOAutomaticKey(object, selector); \
    BOOL notify = key && _NashiKVOBeginAutomatic(object, key, kind, indexSet, 0, nil); \
    ((void (*)(id, SEL, parameters))implementation) arguments; \
    if (notify) _NashiKVOEnd(object, key); \
}

#define INSERT_SINGLE id value, NSUInteger index
#define REMOVE_SINGLE NSUInteger index
#define REPLACE_SINGLE NSUInteger index, id value
#define INSERT_MANY id values, NSIndexSet *indexes
#define REMOVE_MANY NSIndexSet *indexes
#define REPLACE_MANY NSIndexSet *indexes, id values

INDEXED_ACCESSOR(insertOne, NSKeyValueChangeInsertion, INSERT_SINGLE, (object, selector, value, index), _NashiKVOIndex(index))
INDEXED_ACCESSOR(removeOne, NSKeyValueChangeRemoval, REMOVE_SINGLE, (object, selector, index), _NashiKVOIndex(index))
INDEXED_ACCESSOR(replaceOne, NSKeyValueChangeReplacement, REPLACE_SINGLE, (object, selector, index, value), _NashiKVOIndex(index))
INDEXED_ACCESSOR(insertMany, NSKeyValueChangeInsertion, INSERT_MANY, (object, selector, values, indexes), indexes)
INDEXED_ACCESSOR(removeMany, NSKeyValueChangeRemoval, REMOVE_MANY, (object, selector, indexes), indexes)
INDEXED_ACCESSOR(replaceMany, NSKeyValueChangeReplacement, REPLACE_MANY, (object, selector, indexes, values), indexes)

#define SET_ACCESSOR(name, mutation, single) \
static void name(NSObject *object, SEL selector, id argument) { \
    IMP implementation = class_getMethodImplementation(originalClass(object, selector), selector); \
    NSString *key = _NashiKVOAutomaticKey(object, selector); \
    NSSet *objects = single ? [[[NSSet alloc] initWithObject:argument] autorelease] : argument; \
    BOOL notify = key && _NashiKVOBeginAutomatic(object, key, NSKeyValueChangeSetting, nil, mutation, objects); \
    ((void (*)(id, SEL, id))implementation)(object, selector, argument); \
    if (notify) _NashiKVOEnd(object, key); \
}

SET_ACCESSOR(addSetObject, NSKeyValueUnionSetMutation, YES)
SET_ACCESSOR(removeSetObject, NSKeyValueMinusSetMutation, YES)
SET_ACCESSOR(unionSet, NSKeyValueUnionSetMutation, NO)
SET_ACCESSOR(minusSet, NSKeyValueMinusSetMutation, NO)
SET_ACCESSOR(intersectSet, NSKeyValueIntersectSetMutation, NO)

extern void _NashiKVORecordSelector(NSObject *, NSString *, SEL);

void _NashiKVOInstallCollectionAccessors(NSObject *object, Class original, Class subclass, NSString *key) {
    static const struct {
        const char *prefix;
        const char *suffix;
        IMP implementation;
        unsigned arguments;
    } accessors[] = {
        {"insertObject:in", "AtIndex:", (IMP)insertOne, 4},
        {"removeObjectFrom", "AtIndex:", (IMP)removeOne, 3},
        {"replaceObjectIn", "AtIndex:withObject:", (IMP)replaceOne, 4},
        {"insert", ":atIndexes:", (IMP)insertMany, 4},
        {"remove", "AtIndexes:", (IMP)removeMany, 3},
        {"replace", "AtIndexes:with", (IMP)replaceMany, 4},
        {"add", "Object:", (IMP)addSetObject, 3},
        {"remove", "Object:", (IMP)removeSetObject, 3},
        {"add", ":", (IMP)unionSet, 3},
        {"remove", ":", (IMP)minusSet, 3},
        {"intersect", ":", (IMP)intersectSet, 3},
    };
    for (NSUInteger index = 0; index < sizeof accessors / sizeof *accessors; ++index) {
        SEL selector = _NashiKeySelector(key, accessors[index].prefix, YES, accessors[index].suffix);
        if (accessors[index].implementation == (IMP)replaceMany) {
            const char *prefix = sel_getName(selector);
            const char *suffix = sel_getName(_NashiKeySelector(key, "", YES, ":"));
            size_t size = strlen(prefix) + strlen(suffix) + 1;
            char *name = malloc(size);
            if (!name) abort();
            snprintf(name, size, "%s%s", prefix, suffix);
            selector = sel_registerName(name);
            free(name);
        }
        Method method = class_getInstanceMethod(original, selector);
        if (!method || method_getNumberOfArguments(method) != accessors[index].arguments) continue;
        class_addMethod(subclass, selector, accessors[index].implementation, method_getTypeEncoding(method));
        _NashiKVORecordSelector(object, key, selector);
    }
}
