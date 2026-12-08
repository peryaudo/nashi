// SPDX-License-Identifier: Apache-2.0
// The method that prints an index set. The classes are written in Swift (NSIndexSet.swift).
// Swift's own `description` of the root class sends the Objective-C message and cannot be
// overridden from Swift, so the method is added here and its text is made in Swift.

#import <Foundation/NSString.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface NSIndexSet : NSObject
@end

extern NSString *_NashiIndexSetDescription(NSIndexSet *set);

@implementation NSIndexSet (NashiDescription)

- (NSString *)description {
    return _NashiIndexSetDescription(self);
}

@end
