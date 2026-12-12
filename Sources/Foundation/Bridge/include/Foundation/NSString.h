// SPDX-License-Identifier: Apache-2.0
// The string class as far as the bridge between it and Swift's String needs it, declared from
// https://developer.apple.com/documentation/foundation/nsstring: the two primitive methods of
// the class cluster, the initializers of an empty string and of a copy of a string, copying, and the method that reads a
// range of UTF-16 code units. A subclass overrides `length` and `characterAtIndex:`; every
// other member here works through those two. The other members of the class are not declared.
//
// Swift converts between the class and String by the conformance of String to
// _ObjectiveCBridgeable (Bridging.swift of ThirdParty/swift-overlay); `swift_bridge` makes the importer write String
// where a declaration of Objective-C names the class.

#ifndef _FOUNDATION_NSSTRING_H_
#define _FOUNDATION_NSSTRING_H_

#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>

// https://developer.apple.com/documentation/foundation/unichar
typedef unsigned short unichar;

#if defined(__OBJC__)

OBJC_VISIBLE
__attribute__((swift_bridge("Swift.String")))
@interface NSString : NSObject <NSCopying>

@property (readonly) NSUInteger length;
- (unichar)characterAtIndex:(NSUInteger)index;

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
// https://developer.apple.com/documentation/foundation/nsstring/init(string:)-210xa
- (nonnull instancetype)initWithString:(nonnull NSString *)aString;
- (nonnull instancetype)initWithCharacters:(nonnull const unichar *)characters length:(NSUInteger)length;

- (void)getCharacters:(nonnull unichar *)buffer range:(NSRange)range;

@end

#endif

#endif
