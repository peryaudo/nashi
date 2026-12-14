// SPDX-License-Identifier: Apache-2.0
// The members of the root class that the Objective-C runtime library cannot provide by
// itself, because each needs a class of Foundation (NSString, NSMethodSignature). The
// library's own stand-ins answer nil or end the process with a message of the library; here
// each is an unimplemented member instead, but for the four descriptions, which
// Foundation answers when it is loaded. They are part of the module's own library, since
// <objc/NSObject.h> declares them: a client of ObjectiveC that does not load Foundation
// reaches them as well. Every other member of <objc/NSObject.h> is the runtime library's.

#define NASHI_NSOBJECT_IMPLEMENTATION 1
#import <objc/NSObject.h>
#import <objc/runtime.h>
#import "NashiUnimplemented.h"

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

// Foundation makes the NSString for a class or instance (Sources/Foundation/Root/Description.m).
// The four description methods are unimplemented when Foundation is absent.
OBJC_EXTERN NSString *_NashiFoundationObjectDescription(id object) __attribute__((weak, visibility("default")));

@implementation NSObject (NashiRoot)

- (instancetype)initWithNashiReplacement:(NSObject *(^)(NSObject *))resolve {
    NSObject *object = resolve(self);
    if (object == self) return self;

    // An Objective-C initializer consumes the allocated receiver.
    [object retain];
    [self release];
    return (id)object;
}

+ (NSString *)description {
    if (_NashiFoundationObjectDescription == NULL) {
        NASHI_UNIMPLEMENTED("NSObject.description()");
    }
    return _NashiFoundationObjectDescription(self);
}

- (NSString *)description {
    if (_NashiFoundationObjectDescription == NULL) {
        NASHI_UNIMPLEMENTED("NSObject.description");
    }
    return _NashiFoundationObjectDescription(self);
}

+ (NSString *)debugDescription {
    if (_NashiFoundationObjectDescription == NULL) {
        NASHI_UNIMPLEMENTED("NSObject.debugDescription()");
    }
    return [self description];
}

- (NSString *)debugDescription {
    if (_NashiFoundationObjectDescription == NULL) {
        NASHI_UNIMPLEMENTED("NSObject.debugDescription");
    }
    return [self description];
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
    NASHI_UNIMPLEMENTED("NSObject.methodSignatureForSelector:");
}

+ (NSMethodSignature *)instanceMethodSignatureForSelector:(SEL)aSelector {
    NASHI_UNIMPLEMENTED("NSObject.instanceMethodSignatureForSelector:");
}

@end
