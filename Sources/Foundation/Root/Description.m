// SPDX-License-Identifier: Apache-2.0
// What the root class answers to `description` once Foundation is loaded: the module ObjectiveC
// looks for this function by its name (Sources/ObjCRuntime/NSObject.m), and the text is made in
// Swift (Description.swift).

#import <Foundation/NSString.h>

extern NSString *_NashiFoundationDescribe(id object);

OBJC_EXPORT NSString *_NashiFoundationObjectDescription(id object);

NSString *_NashiFoundationObjectDescription(id object) {
    return _NashiFoundationDescribe(object);
}
