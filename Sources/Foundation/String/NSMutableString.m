// SPDX-License-Identifier: Apache-2.0
// The members that <Foundation/NSMutableString.h> declares; none is implemented yet.

#import <Foundation/NSMutableString.h>
#import "../Root/NashiUnimplemented.h"

@implementation NSString (NSMutableCopying)

- (id)mutableCopyWithZone:(NSZone *)zone {
    NASHI_UNIMPLEMENTED("NSString:NSMutableCopying");
}

@end

@implementation NSMutableString

// A body that only reports the member calls no initializer of the superclass.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

- (instancetype)init {
    NASHI_UNIMPLEMENTED("NSMutableString.init()");
}

- (instancetype)initWithCapacity:(NSUInteger)capacity {
    NASHI_UNIMPLEMENTED("NSMutableString.init(capacity:)");
}

#pragma clang diagnostic pop

- (void)appendString:(NSString *)aString {
    NASHI_UNIMPLEMENTED("NSMutableString.append(_:)");
}

- (void)insertString:(NSString *)aString atIndex:(NSUInteger)loc {
    NASHI_UNIMPLEMENTED("NSMutableString.insert(_:at:)");
}

- (void)deleteCharactersInRange:(NSRange)range {
    NASHI_UNIMPLEMENTED("NSMutableString.deleteCharacters(in:)");
}

- (void)replaceCharactersInRange:(NSRange)range withString:(NSString *)aString {
    NASHI_UNIMPLEMENTED("NSMutableString.replaceCharacters(in:with:)");
}

- (void)setString:(NSString *)aString {
    NASHI_UNIMPLEMENTED("NSMutableString.setString(_:)");
}

@end
