// SPDX-License-Identifier: Apache-2.0
// The mutable string class, declared from
// https://developer.apple.com/documentation/foundation/nsmutablestring and the pages of its
// members, and the conformance of the string class to NSMutableCopying that
// https://developer.apple.com/documentation/foundation/nsstring lists
// (docs/spec/Foundation/NSString.md, "What Nashi declares"). The selectors are those of the
// Objective-C side of the same pages. The member that takes comparison options is declared in
// Swift (NSString.swift), where the option set is a type.

#ifndef _FOUNDATION_NSMUTABLESTRING_H_
#define _FOUNDATION_NSMUTABLESTRING_H_

#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>
#include <Foundation/NSString.h>

#if defined(__OBJC__)

@interface NSString (NSMutableCopying) <NSMutableCopying>
@end

OBJC_VISIBLE
@interface NSMutableString : NSString

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithCapacity:(NSUInteger)capacity NS_DESIGNATED_INITIALIZER;

- (void)appendString:(nonnull NSString *)aString;
- (void)insertString:(nonnull NSString *)aString atIndex:(NSUInteger)loc;
- (void)deleteCharactersInRange:(NSRange)range;
- (void)replaceCharactersInRange:(NSRange)range withString:(nonnull NSString *)aString;
- (void)setString:(nonnull NSString *)aString;

@end

#endif

#endif
