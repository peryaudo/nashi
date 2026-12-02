// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Numbers: each function sends one message. The classes
// are written in Swift and have no header, so the methods are declared here by the selectors
// the documentation's Objective-C side names.

#import "Helpers.h"
#import <objc/runtime.h>

@interface NSValue : NSObject
- (nonnull instancetype)initWithBytes:(nonnull const void *)value objCType:(nonnull const char *)type;
- (void)getValue:(nonnull void *)value;
- (void)getValue:(nonnull void *)value size:(NSUInteger)size;
@property (readonly, nonnull) const char *objCType;
@property (readonly, nullable) void *pointerValue;
@property (readonly, nullable) id nonretainedObjectValue;
@property (readonly) NSRange rangeValue;
- (BOOL)isEqualToValue:(nonnull NSValue *)value;
@end

@interface NSNumber : NSValue
- (nonnull instancetype)initWithBool:(BOOL)value;
- (nonnull instancetype)initWithChar:(signed char)value;
- (nonnull instancetype)initWithUnsignedChar:(unsigned char)value;
- (nonnull instancetype)initWithShort:(short)value;
- (nonnull instancetype)initWithUnsignedShort:(unsigned short)value;
- (nonnull instancetype)initWithInt:(int)value;
- (nonnull instancetype)initWithUnsignedInt:(unsigned int)value;
- (nonnull instancetype)initWithInteger:(NSInteger)value;
- (nonnull instancetype)initWithUnsignedInteger:(NSUInteger)value;
- (nonnull instancetype)initWithLongLong:(long long)value;
- (nonnull instancetype)initWithUnsignedLongLong:(unsigned long long)value;
- (nonnull instancetype)initWithFloat:(float)value;
- (nonnull instancetype)initWithDouble:(double)value;
@property (readonly) BOOL boolValue;
@property (readonly) signed char charValue;
@property (readonly) unsigned char unsignedCharValue;
@property (readonly) short shortValue;
@property (readonly) unsigned short unsignedShortValue;
@property (readonly) int intValue;
@property (readonly) unsigned int unsignedIntValue;
@property (readonly) NSInteger integerValue;
@property (readonly) NSUInteger unsignedIntegerValue;
@property (readonly) long long longLongValue;
@property (readonly) unsigned long long unsignedLongLongValue;
@property (readonly) float floatValue;
@property (readonly) double doubleValue;
@property (readonly, nonnull) NSString *stringValue;
- (nonnull NSString *)descriptionWithLocale:(nullable id)locale;
- (BOOL)isEqualToNumber:(nonnull NSNumber *)number;
@end

@interface NSLocale : NSObject
- (nonnull instancetype)initWithLocaleIdentifier:(nonnull NSString *)identifier;
@end

#define MAKE(NAME, TYPE) id NumbersInitWith##NAME(TYPE value) { return [[NSNumber alloc] initWith##NAME:value]; }
MAKE(Bool, BOOL)
MAKE(Char, signed char)
MAKE(UnsignedChar, unsigned char)
MAKE(Short, short)
MAKE(UnsignedShort, unsigned short)
MAKE(Int, int)
MAKE(UnsignedInt, unsigned int)
MAKE(Integer, long)
MAKE(UnsignedInteger, unsigned long)
MAKE(LongLong, long long)
MAKE(UnsignedLongLong, unsigned long long)
MAKE(Float, float)
MAKE(Double, double)

id NumbersInitWithBytes(const void *value, const char *type) {
    return [[NSValue alloc] initWithBytes:value objCType:type];
}

#define READ(NAME, TYPE, SELECTOR) TYPE Numbers##NAME(id number) { return [(NSNumber *)number SELECTOR]; }
READ(BoolValue, BOOL, boolValue)
READ(CharValue, signed char, charValue)
READ(UnsignedCharValue, unsigned char, unsignedCharValue)
READ(ShortValue, short, shortValue)
READ(UnsignedShortValue, unsigned short, unsignedShortValue)
READ(IntValue, int, intValue)
READ(UnsignedIntValue, unsigned int, unsignedIntValue)
READ(IntegerValue, long, integerValue)
READ(UnsignedIntegerValue, unsigned long, unsignedIntegerValue)
READ(LongLongValue, long long, longLongValue)
READ(UnsignedLongLongValue, unsigned long long, unsignedLongLongValue)
READ(FloatValue, float, floatValue)
READ(DoubleValue, double, doubleValue)
READ(StringValue, NSString *, stringValue)
READ(Description, NSString *, description)
READ(DebugDescription, NSString *, debugDescription)
READ(Hash, unsigned long, hash)
READ(ObjCType, const char *, objCType)
READ(PointerValue, void *, pointerValue)
READ(NonretainedObjectValue, id, nonretainedObjectValue)
READ(RangeValue, NSRange, rangeValue)
READ(Copy, id, copy)

NSString *NumbersDescriptionWithLocale(id number, id locale) {
    return [(NSNumber *)number descriptionWithLocale:locale];
}

BOOL NumbersIsEqualToNumber(id number, id other) {
    return [(NSNumber *)number isEqualToNumber:other];
}

BOOL NumbersIsEqualToValue(id value, id other) {
    return [(NSValue *)value isEqualToValue:other];
}

BOOL NumbersIsEqual(id value, id other) {
    return [(NSValue *)value isEqual:other];
}

void NumbersGetValue(id value, void *buffer) {
    [(NSValue *)value getValue:buffer];
}

void NumbersGetValueSize(id value, void *buffer, unsigned long size) {
    [(NSValue *)value getValue:buffer size:size];
}

id NumbersLocale(NSString *identifier) {
    return [[NSLocale alloc] initWithLocaleIdentifier:identifier];
}

BOOL NumbersResponds(Class type, const char *selector) {
    return [type instancesRespondToSelector:sel_registerName(selector)];
}
