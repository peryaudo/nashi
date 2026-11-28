// SPDX-License-Identifier: Apache-2.0
// The headers of the runtime under automatic reference counting, and the helpers the Swift
// half calls.

#import "Helpers.h"
#include <stdio.h>
#include <string.h>

#if !__has_feature(objc_arc)
#error helpers.m is compiled with automatic reference counting
#endif

_Static_assert(__builtin_types_compatible_p(__typeof__(YES), BOOL) && __builtin_types_compatible_p(__typeof__(NO), BOOL), "YES and NO are BOOL");
_Static_assert(OBJC_OLD_DISPATCH_PROTOTYPES == 0 && __builtin_types_compatible_p(IMP, void (*)(void)), "cast before a call");
// In Objective-C what OBJC_ENUM and OBJC_OPTIONS name is the enumeration of that name, of the integer type given.
_Static_assert(__builtin_types_compatible_p(RTShade, enum RTShade) && __builtin_types_compatible_p(RTSides, enum RTSides), "the name is the enumeration");
_Static_assert(sizeof(RTShade) == sizeof(long) && (RTShade)-1 < 0 && sizeof(RTSides) == sizeof(unsigned long) && (RTSides)-1 > 0, "of the integer type given");

static long checks;

void RTCheck(int holds, const char *what, const char *file, int line) {
    checks += 1;
    if (!holds) {
        printf("FAILED (%s:%d): %s\n", file, line, what);
        fflush(stdout);
    }
}

long RTChecks(void) {
    return checks;
}

BOOL RTAnswerYes(void) {
    return YES;
}

void RTSetFlag(BOOL *flag) {
    *flag = YES;
}

@interface RTForwarder : NSObject
@property (nonatomic, strong) RTTracked *target;
@end

@implementation RTForwarder
- (id)forwardingTargetForSelector:(SEL)aSelector {
    return aSelector == @selector(greetingLength) ? self.target : [super forwardingTargetForSelector:aSelector];
}
@end

@interface RTResolver : NSObject
@end

static long resolvedLength(id self, SEL _cmd) {
    return 42;
}

@implementation RTResolver
+ (BOOL)resolveInstanceMethod:(SEL)sel {
    if (sel == @selector(greetingLength)) {
        return class_addMethod(self, sel, (IMP)resolvedLength, "q@:");
    }
    return [super resolveInstanceMethod:sel];
}
@end

void RTAutomaticChecks(void) {
    long before = [RTTracked live];
    @autoreleasepool {
        RTTracked *strong = [[RTTracked alloc] init];
        __weak RTTracked *weak = strong;
        CHECK([RTTracked live] == before + 1 && weak == strong, "a strong and a weak reference");

        static char key;
        NSObject *owner = [[NSObject alloc] init];
        objc_setAssociatedObject(owner, &key, strong, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        strong = nil;
        CHECK(weak != nil && objc_getAssociatedObject(owner, &key) == weak, "an associated object is kept by its owner");
        objc_removeAssociatedObjects(owner);
    }
    CHECK([RTTracked live] == before, "and is released with the association");

    @autoreleasepool {
        RTForwarder *forwarder = [[RTForwarder alloc] init];
        forwarder.target = [[RTTracked alloc] init];
        CHECK([(id)forwarder greetingLength] == 5, "forwardingTargetForSelector: names the object that answers");
        CHECK([(id)[[RTResolver alloc] init] greetingLength] == 42 && [RTResolver instancesRespondToSelector:@selector(greetingLength)], "resolveInstanceMethod: adds the method");
        CHECK([forwarder forwardingTargetForSelector:@selector(count)] == nil && ![RTForwarder resolveClassMethod:@selector(count)], "the root class forwards and resolves nothing");
    }

    Protocol *greeting = @protocol(RTGreeting);
    CHECK(objc_getProtocol("RTGreeting") == greeting && strcmp(protocol_getName(greeting), "RTGreeting") == 0, "a protocol is an object found by name");
    CHECK([greeting isKindOfClass:objc_getClass("Protocol")] && class_getSuperclass(objc_getClass("Protocol")) == [NSObject class], "of the class Protocol, below the root class");
    struct objc_method_description described = protocol_getMethodDescription(greeting, @selector(greetingLength), YES, YES);
    CHECK(described.name == @selector(greetingLength) && described.types != NULL, "protocol_getMethodDescription");

    objc_property_t property = class_getProperty([RTTracked class], "count");
    CHECK(property != NULL && strcmp(property_getName(property), "count") == 0 && property_getAttributes(property) != NULL, "a declared property");
    Ivar ivar = class_getInstanceVariable([RTTracked class], "_count");
    CHECK(ivar != NULL && strcmp(ivar_getName(ivar), "_count") == 0 && ivar_getOffset(ivar) == sizeof(void *), "its instance variable");
    CHECK(sizeof(BOOL) == 1 && YES && !NO && nil == Nil, "BOOL, YES, NO, nil and Nil");

    id nothing = nil;
    Class none = Nil;
    __weak id weakly = nil;
    void (^block)(void) = nil;
    SEL selector = @selector(self);
    CHECK(YES == 1 && NO == 0 && nothing == nil && none == Nil && weakly == nil && block == nil && !nil && !Nil && [nothing self] == nil,
          "YES is 1, NO is 0, and nil and Nil are no object, no class and no block");
    NSObject *object = [[NSObject alloc] init];
    struct objc_super up = { .receiver = object, .super_class = [NSObject class] };
    CHECK(((id (*)(struct objc_super *, SEL))objc_msgSendSuper)(&up, selector) == object && ((id (*)(id, SEL))objc_msgSend)(object, selector) == object,
          "objc_super by its fields under automatic reference counting");
}
