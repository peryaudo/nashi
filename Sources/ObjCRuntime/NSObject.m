// SPDX-License-Identifier: Apache-2.0
// The members of the root class that the Objective-C runtime library cannot provide by
// itself, because each needs a class of Foundation that is not implemented yet (NSString,
// NSMethodSignature). The library's own stand-ins answer nil or end the process with a
// message of the library; here each is an unimplemented member instead. They are part of the
// module's own library, since <objc/NSObject.h> declares them: a client of ObjectiveC that
// does not load Foundation reaches them as well. Every other member of <objc/NSObject.h> is
// the runtime library's.

#import <objc/NSObject.h>
#import "NashiUnimplemented.h"

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation NSObject (NashiRoot)

+ (NSString *)description {
    NASHI_UNIMPLEMENTED("NSObject.description()");
}

- (NSString *)description {
    NASHI_UNIMPLEMENTED("NSObject.description");
}

+ (NSString *)debugDescription {
    NASHI_UNIMPLEMENTED("NSObject.debugDescription()");
}

- (NSString *)debugDescription {
    NASHI_UNIMPLEMENTED("NSObject.debugDescription");
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
    NASHI_UNIMPLEMENTED("NSObject.methodSignatureForSelector:");
}

+ (NSMethodSignature *)instanceMethodSignatureForSelector:(SEL)aSelector {
    NASHI_UNIMPLEMENTED("NSObject.instanceMethodSignatureForSelector:");
}

@end
