// SPDX-License-Identifier: Apache-2.0
// The method that prints a value or a number. The classes are written in Swift (NSValue.swift,
// NSNumber.swift). Swift's own `description` of the root class sends the Objective-C message and
// cannot be overridden from Swift, so the method is added here and its text is made in Swift.

#import <Foundation/NSString.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface NSValue : NSObject
@end

extern NSString *_NashiValueDescription(NSValue *value);

@implementation NSValue (NashiDescription)

- (NSString *)description {
    return _NashiValueDescription(self);
}

@end
