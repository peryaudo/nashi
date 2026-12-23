// SPDX-License-Identifier: Apache-2.0
// Root key-value coding. Section references are to docs/spec/Foundation/KVC.md.

#import <Foundation/NSKeyValueCoding.h>
#import <Foundation/NSNull.h>
#import <CoreGraphics/CGGeometry.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import "NashiUnimplemented.h"
#import "KeyValueObservingInternal.h"
#include <stddef.h>
#include <stdlib.h>
#include <string.h>

extern id _NashiKeyNumber(NSString *, unsigned char);
extern id _NashiKeyOperator(id, NSString *, NSString *);
extern id _NashiRelationship(id, NSString *);
extern id _NashiMutableArray(id, NSString *);
extern id _NashiMutableSet(id, NSString *);

// NSNumber and NSValue are Swift classes. Use their Objective-C entry points
// with the actual argument and return types, including for narrow integers.
#define SCALARS(X) \
    X('B', _Bool, Bool, boolValue) \
    X('c', signed char, Char, charValue) \
    X('C', unsigned char, UnsignedChar, unsignedCharValue) \
    X('s', short, Short, shortValue) \
    X('S', unsigned short, UnsignedShort, unsignedShortValue) \
    X('i', int, Int, intValue) \
    X('I', unsigned int, UnsignedInt, unsignedIntValue) \
    X('q', long long, LongLong, longLongValue) \
    X('Q', unsigned long long, UnsignedLongLong, unsignedLongLongValue) \
    X('f', float, Float, floatValue) \
    X('d', double, Double, doubleValue)

@interface NSValue : NSObject
- (id)initWithBytes:(const void *)bytes objCType:(const char *)type;
- (void)getValue:(void *)bytes size:(NSUInteger)size;
- (const char *)objCType;
@end

@interface NSNumber : NSValue
#define DECLARE(code, T, name, getter) - (id)initWith##name:(T)value; - (T)getter;
SCALARS(DECLARE)
#undef DECLARE
@end

// Make NSString's Swift conversions available to Objective-C callers of KVC.
@implementation NSString (NashiKeyScalarConversions)
#define STRING_SCALAR(code, T, getter) \
    - (T)getter { return [(NSNumber *)_NashiKeyNumber(self, code) getter]; }
STRING_SCALAR('B', _Bool, boolValue)
STRING_SCALAR('i', int, intValue)
STRING_SCALAR('I', unsigned int, unsignedIntValue)
STRING_SCALAR('q', long long, longLongValue)
STRING_SCALAR('f', float, floatValue)
STRING_SCALAR('d', double, doubleValue)
#undef STRING_SCALAR
@end

NSInteger _NashiCompareKeyValues(id a, id b) {
    return ((NSInteger (*)(id, SEL, id))objc_msgSend)(a, sel_registerName("compare:"), b);
}

double _NashiKeyDoubleValue(NSNumber *object) {
    return [object doubleValue];
}

static BOOL isFrameworkClass(Class cls) {
    const char *path = class_getImageName(cls);
    if (!path) return NO;
    const char *slash = strrchr(path, '/');
    const char *image = slash ? slash + 1 : path;
    return strcmp(image, "libFoundation.so") == 0 ||
           strcmp(image, "libUIKit.so") == 0 ||
           strcmp(image, "libCombine.so") == 0 ||
           strcmp(image, "libswiftObjectiveC.so") == 0 ||
           strcmp(image, "libNashiRuntime.so") == 0;
}

// Framework ivars describe Nashi's implementation storage.
Ivar _NashiKeyInstanceVariable(Class cls, const char *name) {
    Ivar ivar = class_getInstanceVariable(cls, name);
    if (!ivar) return NULL;
    Class parent = class_getSuperclass(cls);
    while (parent && class_getInstanceVariable(parent, name) == ivar) {
        cls = parent;
        parent = class_getSuperclass(cls);
    }
    return isFrameworkClass(cls) ? NULL : ivar;
}

// G4, T2. The runtime has no usable encoding for some Swift-only fields.
static Ivar field(id object, NSString *key) {
    Class cls = object_getClass(object);
    if (![cls accessInstanceVariablesDirectly]) return NULL;
    SEL names[] = {
        _NashiKeySelector(key, "_", NO, ""), _NashiKeySelector(key, "_is", YES, ""),
        _NashiKeySelector(key, "", NO, ""), _NashiKeySelector(key, "is", YES, "")
    };
    for (size_t i = 0; i < sizeof names / sizeof *names; i++) {
        Ivar ivar = _NashiKeyInstanceVariable(cls, sel_getName(names[i]));
        if (ivar && ivar_getTypeEncoding(ivar) && *ivar_getTypeEncoding(ivar)) return ivar;
    }
    return NULL;
}

// Type encodings as in Number/TypeEncoding.swift. Strip method qualifiers.
static const char *typeOf(const char *encoding) {
    return encoding + strspn(encoding, "rnNoORV");
}

static void *address(id object, Ivar ivar) {
    return (char *)object + ivar_getOffset(ivar);
}

// Swift classes can describe strong stored properties without an ivar layout.
void _NashiSetKeyObjectIvar(id object, Ivar ivar, id value) {
    const char *name = ivar_getName(ivar);
    for (Class cls = object_getClass(object); cls; cls = class_getSuperclass(cls)) {
        Class parent = class_getSuperclass(cls);
        if (parent && class_getInstanceVariable(parent, name) == ivar) continue;
        if (class_getInstanceVariable(cls, name) != ivar || class_getIvarLayout(cls)) break;

        unsigned int count;
        objc_property_t *properties = class_copyPropertyList(cls, &count);
        BOOL strong = NO;
        for (unsigned int index = 0; index < count && !strong; index++) {
            char *storage = property_copyAttributeValue(properties[index], "V");
            if (storage && strcmp(storage, name) == 0) {
                char *ownership = property_copyAttributeValue(properties[index], "&");
                strong = ownership != NULL;
                free(ownership);
            }
            free(storage);
        }
        free(properties);
        if (strong) {
            id *slot = address(object, ivar);
            id previous = *slot;
            *slot = [value retain];
            [previous release];
            return;
        }
        break;
    }
    object_setIvarWithStrongDefault(object, ivar, value);
}

// A framework class that holds any key, as Core Animation's animations do, answers these.
@protocol NashiKeyContainer
- (id)nashiValueForUndefinedKey:(NSString *)key;
- (void)nashiSetValue:(id)value forUndefinedKey:(NSString *)key;
- (void)nashiSetNilValueForKey:(NSString *)key;
@end

@interface NSObject (NashiKeyValueStructConversions)
- (NSRange)rangeValue;
- (CGPoint)pointValue;
- (CGSize)sizeValue;
- (CGRect)rectValue;
@end

static BOOL isRangeEncoding(const char *type) {
    return strcmp(type, @encode(NSRange)) == 0 || strcmp(type, "{_NSRange=QQ}") == 0;
}

static const char *structFields(const char *type) {
    if (!type || *type != '{') return NULL;
    const char *delimiter = type + strcspn(type, "=}");
    return *delimiter == '=' ? delimiter + 1 : NULL;
}

static const char *afterDoublePair(const char *type) {
    const char *fields = structFields(type);
    return fields && strncmp(fields, "dd}", 3) == 0 ? fields + 3 : NULL;
}

static void unboxGeometry(NSValue *value, const char *type, void *bytes, NSUInteger size) {
    const char *source = typeOf([value objCType]);
    BOOL compatible = strcmp(source, type) == 0;
    if (!compatible) {
        if (strcmp(type, @encode(CGRect)) == 0) {
            const char *fields = structFields(source);
            const char *end = afterDoublePair(afterDoublePair(fields));
            compatible = (fields && strcmp(fields, "dddd}") == 0) ||
                         (end && strcmp(end, "}") == 0);
        } else {
            const char *end = afterDoublePair(source);
            compatible = end && !*end;
        }
    }
    // S8. Incompatible boxes produce zero in every component.
    if (compatible) [value getValue:bytes size:size];
    else memset(bytes, 0, size);
}

static BOOL isPointerEncoding(const char *type) {
    return *type == '^' || *type == ':' || *type == '*';
}

static id readValue(id object, NSString *key, Method method, Ivar ivar, const char *type) {
    // S8. Pointer, selector and C string encodings use the undefined-key hooks.
    if (isPointerEncoding(type)) return [object valueForUndefinedKey:key];
    if (*type == '@' || *type == '#') {
        if (ivar) return object_getIvar(object, ivar);
        return ((id (*)(id, SEL))method_getImplementation(method))(object, method_getName(method));
    }
#define READ(T) (ivar ? *(T *)address(object, ivar) : \
    ((T (*)(id, SEL))method_getImplementation(method))(object, method_getName(method)))
#define BOX(code, T, name, getter) case code: return [[[NSNumber alloc] initWith##name:READ(T)] autorelease];
    switch (*type) {
        SCALARS(BOX)
    }
#undef BOX
    if (ivar) return [[[NSValue alloc] initWithBytes:address(object, ivar) objCType:type] autorelease];
#define VALUE(T) do { T result = READ(T); return [[[NSValue alloc] initWithBytes:&result objCType:type] autorelease]; } while (0)
    if (isRangeEncoding(type)) VALUE(NSRange);
    if (strcmp(type, @encode(CGPoint)) == 0) VALUE(CGPoint);
    if (strcmp(type, @encode(CGSize)) == 0) VALUE(CGSize);
    if (strcmp(type, @encode(CGRect)) == 0) VALUE(CGRect);
#undef VALUE
#undef READ
    NASHI_UNIMPLEMENTED("NSObject.value(forKey:)");
}

static void writeValue(id object, NSString *key, id value, Method method, Ivar ivar, const char *type) {
    if (isPointerEncoding(type)) {
        [object setValue:value forUndefinedKey:key];
        return;
    }
    if (*type == '@' || *type == '#') {
        if (ivar && *type == '@') _NashiSetKeyObjectIvar(object, ivar, value);
        else if (ivar) object_setIvarWithStrongDefault(object, ivar, value);
        else ((void (*)(id, SEL, id))method_getImplementation(method))(object, method_getName(method), value);
        return;
    }
    if (!value) {
        [object setNilValueForKey:key];
        return;
    }
#define WRITE(T, v) do { \
    if (ivar) *(T *)address(object, ivar) = (v); \
    else ((void (*)(id, SEL, T))method_getImplementation(method))(object, method_getName(method), (v)); \
    return; \
} while (0)
// S3, T4. Scalars use the corresponding unwrapping selector.
#define UNBOX(code, T, name, getter) case code: WRITE(T, [(NSNumber *)value getter]);
    switch (*type) {
        SCALARS(UNBOX)
    }
#undef UNBOX
// S8. Prefer the typed conversion selector, then handle supported geometry boxes.
#define STRUCTURE(T, accessor) do { \
    T item; \
    if ([value respondsToSelector:@selector(accessor)] || \
        ![value isKindOfClass:[NSValue class]]) { \
        item = [value accessor]; \
    } else { \
        unboxGeometry(value, type, &item, sizeof item); \
    } \
    WRITE(T, item); \
} while (0)
    if (isRangeEncoding(type)) WRITE(NSRange, [value rangeValue]);
    if (strcmp(type, @encode(CGPoint)) == 0) STRUCTURE(CGPoint, pointValue);
    if (strcmp(type, @encode(CGSize)) == 0) STRUCTURE(CGSize, sizeValue);
    if (strcmp(type, @encode(CGRect)) == 0) STRUCTURE(CGRect, rectValue);
#undef STRUCTURE
#undef WRITE
    NASHI_UNIMPLEMENTED("NSObject.setValue(_:forKey:)");
}

// B2–B5. Keep empty components, which must still go through key lookup.
static NSString *slice(NSString *path, NSUInteger start, NSUInteger length) {
    unichar *units = calloc(length + 1, sizeof(unichar));
    if (!units) abort();
    [path getCharacters:units range:(NSRange){start, length}];
    NSString *part = [[NSString alloc] initWithCharacters:units length:length];
    free(units);
    return [part autorelease];
}

static NSString *split(NSString *path, NSString **tail) {
    NSUInteger length = [path length];
    for (NSUInteger i = 0; i < length; i++) {
        if ([path characterAtIndex:i] == '.') {
            *tail = slice(path, i + 1, length - i - 1);
            return slice(path, 0, i);
        }
    }
    *tail = nil;
    return path;
}

static id destination(id object, NSString *path, NSString **key) {
    while ((*key = split(path, &path)), path) {
        object = [object valueForKey:*key];
    }
    return object;
}

@implementation NSObject (NSKeyValueCoding)

+ (BOOL)accessInstanceVariablesDirectly { return YES; }

- (id)valueForKey:(NSString *)key {
    if (![key length]) return [self valueForUndefinedKey:key];
    SEL names[] = {
        _NashiKeySelector(key, "get", YES, ""), _NashiKeySelector(key, "", NO, ""),
        _NashiKeySelector(key, "is", YES, ""), _NashiKeySelector(key, "_", NO, "")
    };
    for (size_t i = 0; i < sizeof names / sizeof *names; i++) {
        Method method = class_getInstanceMethod(object_getClass(self), names[i]);
        if (!method || method_getNumberOfArguments(method) != 2) continue;
        char *encoding = method_copyReturnType(method);
        id value = readValue(self, key, method, NULL, typeOf(encoding));
        free(encoding);
        return value;
    }
    id relationship = _NashiRelationship(self, key);
    if (relationship) return relationship;
    Ivar ivar = field(self, key);
    if (ivar) return readValue(self, key, NULL, ivar, typeOf(ivar_getTypeEncoding(ivar)));
    return [self valueForUndefinedKey:key];
}

- (void)setValue:(id)value forKey:(NSString *)key {
    if (![key length]) {
        [self setValue:value forUndefinedKey:key];
        return;
    }
    SEL names[] = {_NashiKeySelector(key, "set", YES, ":"), _NashiKeySelector(key, "_set", YES, ":")};
    for (size_t i = 0; i < sizeof names / sizeof *names; i++) {
        Method method = class_getInstanceMethod(object_getClass(self), names[i]);
        if (!method || method_getNumberOfArguments(method) != 3) continue;
        char *encoding = method_copyArgumentType(method, 2);
        writeValue(self, key, value, method, NULL, typeOf(encoding));
        free(encoding);
        return;
    }
    Ivar ivar = field(self, key);
    if (ivar) {
        BOOL notify = _NashiKVOBeginAutomatic(self, key, NSKeyValueChangeSetting, nil, 0, nil);
        writeValue(self, key, value, NULL, ivar, typeOf(ivar_getTypeEncoding(ivar)));
        if (notify) _NashiKVOEnd(self, key);
    } else [self setValue:value forUndefinedKey:key];
}

- (BOOL)validateValue:(id *)ioValue forKey:(NSString *)key error:(NSError **)error {
    SEL selector = _NashiKeySelector(key, "validate", YES, ":error:");
    if (![self respondsToSelector:selector]) return YES;
    return ((BOOL (*)(id, SEL, id *, NSError **))objc_msgSend)(self, selector, ioValue, error);
}

- (NSMutableArray *)mutableArrayValueForKey:(NSString *)key {
    return _NashiMutableArray(self, key);
}

- (NSMutableSet *)mutableSetValueForKey:(NSString *)key {
    return _NashiMutableSet(self, key);
}

- (id)valueForKeyPath:(NSString *)path {
    NSString *tail;
    NSString *key = split(path, &tail);
    if ([key length] && [key characterAtIndex:0] == '@' &&
        ([self isKindOfClass:[NSArray class]] || [self isKindOfClass:[NSSet class]] ||
         [self isKindOfClass:objc_getClass("NSOrderedSet")])) {
        return _NashiKeyOperator(self, key, tail);
    }
    id next = [self valueForKey:key];
    return tail ? [next valueForKeyPath:tail] : next;
}

- (void)setValue:(id)value forKeyPath:(NSString *)path {
    NSString *key;
    id object = destination(self, path, &key);
    [object setValue:value forKey:key];
}

- (BOOL)validateValue:(id *)ioValue forKeyPath:(NSString *)path error:(NSError **)error {
    NSString *key;
    id object = destination(self, path, &key);
    return [object validateValue:ioValue forKey:key error:error];
}

- (NSMutableArray *)mutableArrayValueForKeyPath:(NSString *)path {
    NSString *key;
    id object = destination(self, path, &key);
    return [object mutableArrayValueForKey:key];
}

- (NSMutableSet *)mutableSetValueForKeyPath:(NSString *)path {
    NSString *key;
    id object = destination(self, path, &key);
    return [object mutableSetValueForKey:key];
}

// U1, T5. Raising these exceptions requires NSException.
- (id)valueForUndefinedKey:(NSString *)key {
    if ([self respondsToSelector:@selector(nashiValueForUndefinedKey:)])
        return [(id<NashiKeyContainer>)self nashiValueForUndefinedKey:key];
    NASHI_UNIMPLEMENTED("NSObject.value(forUndefinedKey:)");
}

- (void)setValue:(id)value forUndefinedKey:(NSString *)key {
    if ([self respondsToSelector:@selector(nashiSetValue:forUndefinedKey:)]) {
        [(id<NashiKeyContainer>)self nashiSetValue:value forUndefinedKey:key];
        return;
    }
    NASHI_UNIMPLEMENTED("NSObject.setValue(_:forUndefinedKey:)");
}

- (void)setNilValueForKey:(NSString *)key {
    if ([self respondsToSelector:@selector(nashiSetNilValueForKey:)]) {
        [(id<NashiKeyContainer>)self nashiSetNilValueForKey:key];
        return;
    }
    NASHI_UNIMPLEMENTED("NSObject.setNilValueForKey(_:)");
}

- (NSDictionary *)dictionaryWithValuesForKeys:(NSArray *)keys {
    NSMutableDictionary *values = [[NSMutableDictionary alloc] init];
    for (NSString *key in keys) {
        [values setObject:[self valueForKey:key] ?: [NSNull null] forKey:key];
    }
    NSDictionary *result = [values copy];
    [values release];
    return [result autorelease];
}

- (void)setValuesForKeysWithDictionary:(NSDictionary *)keyedValues {
    for (NSString *key in keyedValues) {
        id value = [keyedValues objectForKey:key];
        [self setValue:value == [NSNull null] ? nil : value forKey:key];
    }
}

@end
