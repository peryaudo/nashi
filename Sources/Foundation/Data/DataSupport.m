// SPDX-License-Identifier: Apache-2.0
// The methods that print a data object. The class is written in Swift (NSData.swift). Swift's
// own `description` of the root class sends the Objective-C message and cannot be overridden
// from Swift, so the methods are added here and their texts are made in Swift (DataText.swift).

#import <Foundation/NSString.h>

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@interface NSData : NSObject
@end

extern NSString *_NashiDataDescription(NSData *data);
extern NSString *_NashiDataDebugDescription(NSData *data);

@implementation NSData (NashiDescription)

- (NSString *)description {
    return _NashiDataDescription(self);
}

- (NSString *)debugDescription {
    return _NashiDataDebugDescription(self);
}

@end
