// SPDX-License-Identifier: Apache-2.0
// The method that prints a notification. The class is written in Swift (NSNotification.swift).
// Swift's own `description` of the root class sends the Objective-C message and cannot be
// overridden from Swift, so the method is added here and its text is made in Swift.

#import <Foundation/NSString.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface NSNotification : NSObject
@end

extern NSString *_NashiNotificationDescription(NSNotification *notification);

@implementation NSNotification (NashiDescription)

- (NSString *)description {
    return _NashiNotificationDescription(self);
}

@end
