// SPDX-License-Identifier: Apache-2.0
// NSString as far as the bridge to Swift's String needs it
// (https://developer.apple.com/documentation/foundation/nsstring). The class is the abstract
// head of a class cluster: it answers everything here through the two primitive methods,
// `length` and `characterAtIndex:`, which a subclass overrides. Allocating the class itself
// gives an instance of the one concrete class of this file, an immutable string that holds its
// UTF-16 code units; a copy of any other string is such an instance too.
//
// Where the documentation says a method raises an exception (an index or a range beyond the
// end, a primitive method that no subclass overrides), the member is unimplemented: there is
// no NSException yet.

#import <Foundation/NSMutableString.h>
#import <Foundation/NSString.h>
#import "../Root/NashiUnimplemented.h"
#import "Collections.h"
#import "../String/StringStorage.h"
#include <objc/runtime.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

// https://developer.apple.com/documentation/foundation/nsstring/encoding
enum { ASCIIEncoding = 1, UTF8Encoding = 4 };
// https://developer.apple.com/documentation/foundation/nsstring/compareoptions/literal
enum { LiteralSearch = 2 };

static BOOL holds(NSUInteger length, NSRange range) {
    return range.location <= length && range.length <= length - range.location;
}

@interface _NashiUTF16String : NSString {
  @package
    NSUInteger _length;
    unichar *_characters;
}
@end

@implementation _NashiUTF16String

- (NSUInteger)length {
    return _length;
}

- (unichar)characterAtIndex:(NSUInteger)index {
    if (index >= _length) {
        NASHI_UNIMPLEMENTED("NSString.character(at:)");
    }
    return _characters[index];
}

- (void)getCharacters:(unichar *)buffer range:(NSRange)range {
    if (!holds(_length, range)) {
        NASHI_UNIMPLEMENTED("NSString.getCharacters(_:range:)");
    }
    if (range.length > 0) {
        memcpy(buffer, _characters + range.location, range.length * sizeof(unichar));
    }
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

- (void)dealloc {
    free(_characters);
    [super dealloc];
}

@end

// The scalar that begins at `index`, which is below `end`, and the number of code units it
// takes. A surrogate that has no partner inside the range is no scalar.
static BOOL scalarAt(NSString *string, NSUInteger index, NSUInteger end, uint32_t *scalar, NSUInteger *units) {
    unichar first = [string characterAtIndex:index];
    if (first < 0xD800 || first > 0xDFFF) {
        *scalar = first;
        *units = 1;
        return YES;
    }
    if (first > 0xDBFF || index + 1 >= end) {
        return NO;
    }
    unichar second = [string characterAtIndex:index + 1];
    if (second < 0xDC00 || second > 0xDFFF) {
        return NO;
    }
    *scalar = 0x10000 + (((uint32_t)first - 0xD800) << 10) + ((uint32_t)second - 0xDC00);
    *units = 2;
    return YES;
}

static NSUInteger encodeUTF8(uint32_t scalar, uint8_t bytes[4]) {
    if (scalar < 0x80) {
        bytes[0] = (uint8_t)scalar;
        return 1;
    }
    if (scalar < 0x800) {
        bytes[0] = (uint8_t)(0xC0 | (scalar >> 6));
        bytes[1] = (uint8_t)(0x80 | (scalar & 0x3F));
        return 2;
    }
    if (scalar < 0x10000) {
        bytes[0] = (uint8_t)(0xE0 | (scalar >> 12));
        bytes[1] = (uint8_t)(0x80 | ((scalar >> 6) & 0x3F));
        bytes[2] = (uint8_t)(0x80 | (scalar & 0x3F));
        return 3;
    }
    bytes[0] = (uint8_t)(0xF0 | (scalar >> 18));
    bytes[1] = (uint8_t)(0x80 | ((scalar >> 12) & 0x3F));
    bytes[2] = (uint8_t)(0x80 | ((scalar >> 6) & 0x3F));
    bytes[3] = (uint8_t)(0x80 | (scalar & 0x3F));
    return 4;
}

NSString *_NashiShortStringCreate(const unichar *characters, NSUInteger length) {
    // Not sent -init, which gives the empty string of the cluster in place of its receiver.
    _NashiUTF16String *string = [_NashiUTF16String alloc];
    if (length > 0) {
        if (length > SIZE_MAX / sizeof(unichar) || (string->_characters = malloc(length * sizeof(unichar))) == NULL) {
            abort();
        }
        memcpy(string->_characters, characters, length * sizeof(unichar));
        string->_length = length;
    }
    return string;
}

enum { HashedUnits = 96, HashedPart = 32 };

// The hash of a string of `length` units of which `units` holds the ones read: all of them, or,
// of a string of more than HashedUnits units, the first, the middle and the last HashedPart (the
// method `hash` of NSString below).
static NSUInteger hashOfUnits(const unichar *units, NSUInteger length) {
    NSUInteger count = length <= HashedUnits ? length : HashedUnits;
    NSUInteger result = length, index = 0;
    for (; index + 4 <= count; index += 4) {
        result = result * 67503105U + ((units[index] * 257U + units[index + 1]) * 257U + units[index + 2]) * 257U + units[index + 3];
    }
    for (; index < count; index++) {
        result = result * 257U + units[index];
    }
    return result + (result << (length & 31));
}

NSUInteger _NashiHashOfASCII(const uint8_t *bytes, NSUInteger length) {
    unichar units[HashedUnits];
    if (length <= HashedUnits) {
        for (NSUInteger index = 0; index < length; index++) {
            units[index] = bytes[index];
        }
    } else {
        NSUInteger middle = (length >> 1) - HashedPart / 2;
        for (NSUInteger index = 0; index < HashedPart; index++) {
            units[index] = bytes[index];
            units[HashedPart + index] = bytes[middle + index];
            units[2 * HashedPart + index] = bytes[length - HashedPart + index];
        }
    }
    return hashOfUnits(units, length);
}

@implementation NSString

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSString class]) {
        return [_NashiUTF16String allocWithZone:zone];
    }
    return [super allocWithZone:zone];
}

// https://developer.apple.com/documentation/foundation/nsstring/init(): the class itself gives
// the empty string, which is no instance of the short class (docs/spec/Foundation/NSString.md,
// A1).
- (instancetype)init {
    if ([self isMemberOfClass:[_NashiUTF16String class]]) {
        [self release];
        return (id)_NashiStringCreate(NULL, 0);
    }
    return [super init];
}

// https://developer.apple.com/documentation/foundation/nsstring/init(characters:length:)
// The class itself gives the object that holds the text, which is another object than the
// receiver where the text is not short; a mutable string takes the text as its content; another
// subclass of the cluster has no storage this class could fill.
- (instancetype)initWithCharacters:(const unichar *)characters length:(NSUInteger)length {
    if ([self isMemberOfClass:[_NashiUTF16String class]]) {
        [self release];
        return (id)_NashiStringCreate(characters, length);
    }
    self = [self init];
    if (self == nil || _NashiStringFill(self, characters, length) || length == 0) {
        return self;
    }
    NASHI_UNIMPLEMENTED("NSString.init(characters:length:)");
}

// https://developer.apple.com/documentation/foundation/nsstring/init(string:)-210xa
// The class itself reads the object the standard library makes of a String as the initializers
// that take UTF-8 read their bytes: a U+FEFF that begins the text is dropped, and what is left
// of a text that was the mark alone is an empty instance of the short class
// (docs/spec/Foundation/NSString.md, O-S). Those objects are the instances of the class the
// library derives from NSString under this name (stdlib/public/core/StringBridge.swift and
// stdlib/public/stubs/SwiftNativeNSXXXBase.mm.gyb of swiftlang/swift); every other string,
// an application's own subclass among them, is taken code unit by code unit.
- (instancetype)initWithString:(NSString *)aString {
    NSUInteger length = [aString length];
    unichar *characters = NULL;
    if (length > 0) {
        if (length > SIZE_MAX / sizeof(unichar) || (characters = malloc(length * sizeof(unichar))) == NULL) {
            abort();
        }
        [aString getCharacters:characters range:(NSRange){0, length}];
    }
    Class bridged = objc_lookUpClass("__SwiftNativeNSStringBase");
    BOOL ofString = bridged != Nil && [aString isKindOfClass:bridged];
    if (length > 0 && characters[0] == 0xFEFF && ofString && [self isMemberOfClass:[_NashiUTF16String class]]) {
        [self release];
        self = (id)(length == 1 ? _NashiShortStringCreate(NULL, 0) : _NashiStringCreate(characters + 1, length - 1));
    } else {
        self = [self initWithCharacters:characters length:length];
    }
    free(characters);
    return self;
}

- (NSUInteger)length {
    NASHI_UNIMPLEMENTED("NSString.length");
}

- (unichar)characterAtIndex:(NSUInteger)index {
    NASHI_UNIMPLEMENTED("NSString.character(at:)");
}

- (void)getCharacters:(unichar *)buffer range:(NSRange)range {
    if (!holds([self length], range)) {
        NASHI_UNIMPLEMENTED("NSString.getCharacters(_:range:)");
    }
    for (NSUInteger offset = 0; offset < range.length; offset++) {
        buffer[offset] = [self characterAtIndex:range.location + offset];
    }
}

// The copy is immutable whatever the receiver is, so it takes the code units as they are now.
- (id)copyWithZone:(NSZone *)zone {
    return [[NSString alloc] initWithString:self];
}

// https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:), which a
// string answers as https://developer.apple.com/documentation/foundation/nsstring/isequal(to:)
// does once the other object is a string: by a literal comparison of the UTF-16 code units. An
// object that is no string is not equal; so does the standard library answer for a bridged
// String (stdlib/public/core/StringStorageBridge.swift of swiftlang/swift).
- (BOOL)isEqual:(id)object {
    if (object == self) {
        return YES;
    }
    if (object == nil || ![object isKindOfClass:[NSString class]]) {
        return NO;
    }
    NSString *other = object;
    NSUInteger length = [self length];
    if ([other length] != length) {
        return NO;
    }
    for (NSUInteger index = 0; index < length; index++) {
        if ([self characterAtIndex:index] != [other characterAtIndex:index]) {
            return NO;
        }
    }
    return YES;
}

// https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash
// Equal strings have equal hashes. The value is the one CoreFoundation computes for the code
// units of a string (__CFStrHashCharacters and CFStringHashNSString in
// Sources/CoreFoundation/CFString.c of swiftlang/swift-corelibs-foundation): of a string of
// more than 96 units only the first, the middle and the last 32 are read, which is what the
// oracle shows (docs/spec/Foundation/NSString.md, A10). The method is adapted from those
// functions, Copyright Apple Inc. and the Swift project authors, Apache License v2.0 with Runtime
// Library Exception; the record is in THIRD_PARTY_NOTICES.md.
- (NSUInteger)hash {
    unichar units[HashedUnits];
    NSUInteger length = [self length];
    if (length <= HashedUnits) {
        [self getCharacters:units range:(NSRange){0, length}];
    } else {
        [self getCharacters:units range:(NSRange){0, HashedPart}];
        [self getCharacters:units + HashedPart range:(NSRange){(length >> 1) - HashedPart / 2, HashedPart}];
        [self getCharacters:units + 2 * HashedPart range:(NSRange){length - HashedPart, HashedPart}];
    }
    return hashOfUnits(units, length);
}

#pragma mark - Members the Swift standard library sends that the header does not declare yet

// https://developer.apple.com/documentation/foundation/nsstring/getbytes(_:maxlength:usedlength:encoding:options:range:remaining:)
// for the two encodings and the one value of the options that the standard library asks for
// (stdlib/public/core/StringBridge.swift of swiftlang/swift). Whole characters are converted
// until the buffer is full or one cannot be converted, as the page says; the standard library
// passes no buffer to ask for the number of bytes alone.
- (BOOL)getBytes:(void *)buffer maxLength:(NSUInteger)maxLength usedLength:(NSUInteger *)usedLength encoding:(NSUInteger)encoding
         options:(NSUInteger)options range:(NSRange)range remainingRange:(NSRange *)leftover {
    if ((encoding != ASCIIEncoding && encoding != UTF8Encoding) || options != 0 || !holds([self length], range)) {
        NASHI_UNIMPLEMENTED("NSString.getBytes(_:maxLength:usedLength:encoding:options:range:remaining:)");
    }
    NSUInteger index = range.location, end = range.location + range.length, used = 0;
    while (index < end) {
        uint32_t scalar;
        NSUInteger units, count;
        uint8_t bytes[4];
        if (!scalarAt(self, index, end, &scalar, &units)) {
            break;
        }
        if (encoding == UTF8Encoding) {
            count = encodeUTF8(scalar, bytes);
        } else if (scalar < 0x80) {
            bytes[0] = (uint8_t)scalar;
            count = 1;
        } else {
            break;
        }
        if (buffer != NULL) {
            if (count > maxLength - used) {
                break;
            }
            memcpy((uint8_t *)buffer + used, bytes, count);
        }
        used += count;
        index += units;
    }
    if (usedLength != NULL) {
        *usedLength = used;
    }
    if (leftover != NULL) {
        *leftover = (NSRange){index, end - index};
    }
    return index > range.location;
}

// https://developer.apple.com/documentation/foundation/nsstring/compare(_:options:range:locale:)
// for a literal search without a locale, which is what the standard library asks for: the code
// units of the range are compared with those of the other string, one by one.
- (NSInteger)compare:(NSString *)string options:(NSUInteger)options range:(NSRange)range locale:(id)locale {
    if (options != LiteralSearch || locale != nil || string == nil || !holds([self length], range)) {
        NASHI_UNIMPLEMENTED("NSString.compare(_:options:range:locale:)");
    }
    NSUInteger otherLength = [string length];
    NSUInteger shared = range.length < otherLength ? range.length : otherLength;
    for (NSUInteger offset = 0; offset < shared; offset++) {
        unichar mine = [self characterAtIndex:range.location + offset], other = [string characterAtIndex:offset];
        if (mine != other) {
            return mine < other ? -1 : 1;
        }
    }
    return range.length == otherLength ? 0 : (range.length < otherLength ? -1 : 1);
}

// https://developer.apple.com/documentation/foundation/nsstring/description: the string itself.
- (NSString *)description {
    return self;
}

@end
