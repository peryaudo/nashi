// SPDX-License-Identifier: Apache-2.0
// The mutable string class (https://developer.apple.com/documentation/foundation/nsmutablestring)
// and the objects the string class makes of text that is not short. The class holds its UTF-16
// code units itself. An immutable string that is not short is an instance of this class that
// refuses every change: the oracle answered `is NSMutableString` with true for such strings
// (docs/spec/Foundation/NSString.md, O-M and A22).

#import <Foundation/NSMutableString.h>
#import "StringStorage.h"
#import "../Root/NashiUnimplemented.h"
#include <objc/runtime.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

@implementation NSString (NSMutableCopying)

- (id)mutableCopyWithZone:(NSZone *)zone {
    return [[NSMutableString alloc] initWithString:self];
}

@end

@implementation NSMutableString {
    NSUInteger _length;
    NSUInteger _capacity;
    unichar *_characters;
    BOOL _frozen;
    BOOL _wide;
}

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)init {
    return [super init];
}

- (instancetype)initWithCapacity:(NSUInteger)capacity {
    return [super init];
}

- (void)dealloc {
    free(_characters);
    [super dealloc];
}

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
    // NSCoding.md Y15, NSString.md D3-D4. Subclasses may own the characters.
    if (object_getClass(self) != [NSMutableString class]) {
        [super getCharacters:buffer range:range];
        return;
    }
    if (range.location > _length || range.length > _length - range.location) {
        NASHI_UNIMPLEMENTED("NSString.getCharacters(_:range:)");
    }
    if (range.length > 0) {
        memcpy(buffer, _characters + range.location, range.length * sizeof(unichar));
    }
}

- (id)copyWithZone:(NSZone *)zone {
    if (_frozen) {
        return [self retain];
    }
    if (object_getClass(self) != [NSMutableString class]) {
        return [super copyWithZone:zone];
    }
    return _NashiStringCreate(_characters, _length);
}

// Replaces `range`, which the caller has checked, with `count` code units that are not part of
// the receiver's own storage.
- (void)_nashiReplace:(NSRange)range with:(const unichar *)characters count:(NSUInteger)count {
    NSUInteger tail = _length - range.location - range.length;
    if (count > range.length && count - range.length > (SIZE_MAX / sizeof(unichar)) - _length) {
        abort();
    }
    NSUInteger length = _length - range.length + count;
    if (length > _capacity) {
        NSUInteger capacity = _capacity < 8 ? 8 : _capacity;
        while (capacity < length) {
            capacity = capacity > (SIZE_MAX / sizeof(unichar)) / 2 ? length : capacity * 2;
        }
        unichar *grown = realloc(_characters, capacity * sizeof(unichar));
        if (grown == NULL) {
            abort();
        }
        _characters = grown;
        _capacity = capacity;
    }
    if (tail > 0 && count != range.length) {
        memmove(_characters + range.location + count, _characters + range.location + range.length, tail * sizeof(unichar));
    }
    if (count > 0) {
        memcpy(_characters + range.location, characters, count * sizeof(unichar));
    }
    for (NSUInteger index = 0; index < count && !_wide; index++) {
        _wide = characters[index] > 0x7F;
    }
    _length = length;
}

- (void)replaceCharactersInRange:(NSRange)range withString:(NSString *)aString {
    if (_frozen) {
        NASHI_UNIMPLEMENTED("NSMutableString.replaceCharacters(in:with:)");
    }
    if (range.location > _length || range.length > _length - range.location) {
        NASHI_UNIMPLEMENTED("NSMutableString.replaceCharacters(in:with:)");
    }
    NSUInteger count = [aString length];
    unichar *copy = NULL;
    if (count > 0) {
        if (count > SIZE_MAX / sizeof(unichar) || (copy = malloc(count * sizeof(unichar))) == NULL) {
            abort();
        }
        [aString getCharacters:copy range:(NSRange){0, count}];
    }
    [self _nashiReplace:range with:copy count:count];
    free(copy);
}

- (void)appendString:(NSString *)aString {
    [self replaceCharactersInRange:(NSRange){_length, 0} withString:aString];
}

- (void)insertString:(NSString *)aString atIndex:(NSUInteger)loc {
    if (loc > _length) {
        NASHI_UNIMPLEMENTED("NSMutableString.insert(_:at:)");
    }
    [self replaceCharactersInRange:(NSRange){loc, 0} withString:aString];
}

- (void)deleteCharactersInRange:(NSRange)range {
    if (_frozen) {
        NASHI_UNIMPLEMENTED("NSMutableString.deleteCharacters(in:)");
    }
    if (range.location > _length || range.length > _length - range.location) {
        NASHI_UNIMPLEMENTED("NSMutableString.deleteCharacters(in:)");
    }
    [self _nashiReplace:range with:NULL count:0];
}

- (void)setString:(NSString *)aString {
    [self replaceCharactersInRange:(NSRange){0, _length} withString:aString];
}

BOOL _NashiStringFill(NSString *string, const unichar *characters, NSUInteger length) {
    if (![string isKindOfClass:[NSMutableString class]]) {
        return NO;
    }
    NSMutableString *mutable = (NSMutableString *)string;
    if (mutable->_frozen) {
        return NO;
    }
    [mutable _nashiReplace:(NSRange){0, mutable->_length} with:characters count:length];
    return YES;
}

// Whether text is held by the short class, as the oracle recorded it for every length and
// every ASCII code unit (docs/spec/Foundation/NSString.md, A22): one to seven code units below
// U+0080, eight or nine of the 64 characters of the first set, ten or eleven of the 32 of the
// second.
enum { ShortStringLimit = 11 };

static BOOL isShort(const unichar *characters, NSUInteger length) {
    static const char sixtyFour[] = " -./0123456789ABCDEFGHIJKLMNOPRSTUVWXY_abcdefghijklmnoprstuvwxyz";
    static const char thirtyTwo[] = " .0134CIMRSTacdefghijklmnoprstux";
    if (length == 0 || length > ShortStringLimit) {
        return NO;
    }
    const char *set = length <= 7 ? NULL : (length <= 9 ? sixtyFour : thirtyTwo);
    size_t members = length <= 9 ? sizeof sixtyFour - 1 : sizeof thirtyTwo - 1;
    for (NSUInteger index = 0; index < length; index++) {
        if (characters[index] > 0x7F || (set != NULL && memchr(set, (int)characters[index], members) == NULL)) {
            return NO;
        }
    }
    return YES;
}

NSString *_NashiStringCreate(const unichar *characters, NSUInteger length) {
    if (isShort(characters, length)) {
        return _NashiShortStringCreate(characters, length);
    }
    NSMutableString *string = [[NSMutableString alloc] init];
    [string _nashiReplace:(NSRange){0, 0} with:characters count:length];
    string->_frozen = YES;
    return string;
}

// Whether the storage has ever held a code unit outside ASCII: a mutable string answers
// `fastestEncoding` from that and not from what it holds now (docs/spec/Foundation/NSString.md,
// O-E).
int _NashiStringEverWide(NSString *string) {
    return [string isKindOfClass:[NSMutableString class]] && ((NSMutableString *)string)->_wide;
}

__attribute__((visibility("hidden")))
int _NashiStringHasFrozenStorage(NSString *string) {
    return [string isKindOfClass:[NSMutableString class]] && ((NSMutableString *)string)->_frozen;
}

@end

// swiftlang/swift stdlib/public/core/StringBridge.swift asks for a short object
// before falling back to its own storage. Use the same test as init(characters:length:).
@implementation NSString (NashiShortStringBridge)

+ (id)newTaggedNSStringWithASCIIBytes_:(const char *)bytes length_:(NSInteger)length {
    if (length <= 0 || length > ShortStringLimit) {
        return nil;
    }
    unichar characters[ShortStringLimit];
    for (NSInteger index = 0; index < length; index++) {
        characters[index] = (unsigned char)bytes[index];
    }
    return isShort(characters, length) ? _NashiShortStringCreate(characters, length) : nil;
}

@end

@interface _NashiStringBytes : NSObject
@end

@implementation _NashiStringBytes {
  @public
    char *_bytes;
}

- (void)dealloc {
    free(_bytes);
    [super dealloc];
}

@end

const char *_NashiStringAutoreleasedBytes(const void *bytes, NSUInteger length) {
    _NashiStringBytes *holder = [[_NashiStringBytes alloc] init];
    holder->_bytes = calloc(length + 4, 1);
    if (holder->_bytes == NULL) {
        abort();
    }
    memcpy(holder->_bytes, bytes, length);
    [holder autorelease];
    return holder->_bytes;
}
