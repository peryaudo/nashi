// SPDX-License-Identifier: Apache-2.0
// What of NSDate is not expressed in Swift (NSDate.swift): the method that prints a date, since
// Swift's own `description` of the root class sends the Objective-C message and cannot be
// overridden from Swift, and a date of the class of another, whose initializer a subclass
// overrides without declaring it `required`.

#import <Foundation/NSString.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface NSDate : NSObject
- (instancetype)initWithTimeIntervalSinceReferenceDate:(double)interval;
@end

extern NSString *_NashiDateDescription(NSDate *date);

@implementation NSDate (NashiDescription)

- (NSString *)description {
    return _NashiDateDescription(self);
}

- (NSString *)debugDescription {
    return _NashiDateDescription(self);
}

@end

// The caller owns the date.
__attribute__((visibility("hidden")))
NSDate *_NashiDateOfClass(NSDate *date, double interval) {
    return [[[date class] alloc] initWithTimeIntervalSinceReferenceDate:interval];
}
