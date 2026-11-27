// SPDX-License-Identifier: Apache-2.0
// Forwarding: a message no method answers goes to +resolveInstanceMethod: or
// +resolveClassMethod: first, and a method added there answers it from then on; otherwise it
// goes to the forward handler with the receiver, the selector and every argument register as
// the caller left them, and the handler's result returns to the caller. Without a handler the
// runtime names the message and aborts (the mode "unrecognized", run by the test separately).

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include "check.h"

static int resolve_calls;
static int class_resolve_calls;

static int resolved_method(id self, SEL _cmd, int n) { return n * 3; }
static int resolved_class_method(id self, SEL _cmd) { return 808; }

@interface Lazy : NSObject
@end
@implementation Lazy
+ (BOOL)resolveInstanceMethod:(SEL)sel {
    resolve_calls++;
    if (sel == sel_registerName("triple:")) {
        class_addMethod(self, sel, (IMP)resolved_method, "i@:i");
        return YES;
    }
    return [super resolveInstanceMethod:sel];
}
+ (BOOL)resolveClassMethod:(SEL)sel {
    class_resolve_calls++;
    if (sel == sel_registerName("made")) {
        class_addMethod(object_getClass(self), sel, (IMP)resolved_class_method, "i@:");
        return YES;
    }
    return [super resolveClassMethod:sel];
}
@end

@interface LazyChild : Lazy
@end
@implementation LazyChild
@end

static int forwards;
static id forwarded_self;
static SEL forwarded_sel;

// What the handler is entered with is what the caller passed: read it as the caller typed it.
static double forward_handler(id self, SEL _cmd, long a, double b, long c, double d,
                              long e, long f, long g, long h, long onStack)
{
    forwards++;
    forwarded_self = self;
    forwarded_sel = _cmd;
    return a + b + c + d + e + f + g + h + onStack;
}

int main(int argc, char **argv)
{
    Lazy *lazy = [[Lazy alloc] init];
    SEL unknown = sel_registerName("neverImplemented:");

    if (argc > 1 && strcmp(argv[1], "unrecognized") == 0) {
        // No handler is installed: the runtime reports the message and aborts.
        printf("sending\n");
        fflush(stdout);
        ((void (*)(id, SEL, int))objc_msgSend)(lazy, unknown, 1);
        printf("returned\n");
        return 0;
    }
    if (argc > 1 && strcmp(argv[1], "unrecognized-class") == 0) {
        printf("sending\n");
        fflush(stdout);
        ((void (*)(id, SEL))objc_msgSend)([LazyChild class], sel_registerName("noClassMethod"));
        printf("returned\n");
        return 0;
    }

    // Dynamic resolution, asked once per class and selector.
    SEL triple = sel_registerName("triple:");
    CHECK(![Lazy instancesRespondToSelector:unknown]);
    resolve_calls = 0;
    CHECK(((int (*)(id, SEL, int))objc_msgSend)(lazy, triple, 14) == 42);
    CHECK(resolve_calls == 1);
    CHECK(((int (*)(id, SEL, int))objc_msgSend)(lazy, triple, 5) == 15);
    CHECK(resolve_calls == 1);
    CHECK([lazy respondsToSelector:triple]);
    CHECK(class_getInstanceMethod([Lazy class], triple) != NULL);
    // A subclass inherits the method that was added.
    LazyChild *child = [[LazyChild alloc] init];
    CHECK(((int (*)(id, SEL, int))objc_msgSend)(child, triple, 2) == 6);

    class_resolve_calls = 0;
    CHECK(((int (*)(id, SEL))objc_msgSend)([Lazy class], sel_registerName("made")) == 808);
    CHECK(class_resolve_calls == 1);
    CHECK(((int (*)(id, SEL))objc_msgSend)([LazyChild class], sel_registerName("made")) == 808);
    CHECK([Lazy respondsToSelector:sel_registerName("made")]);

    // respondsToSelector: asks the resolver and answers NO for what it declines.
    resolve_calls = 0;
    CHECK(![lazy respondsToSelector:unknown]);
    CHECK(resolve_calls >= 1);

    // The IMP of an unanswered selector is the forwarding entry point, and never NULL.
    IMP forwardImp = class_getMethodImplementation([Lazy class], unknown);
    CHECK(forwardImp == (IMP)_objc_msgForward);
    CHECK(class_getInstanceMethod([Lazy class], unknown) == NULL);

    // The forward handler.
    objc_setForwardHandler((void *)forward_handler, (void *)forward_handler);
    typedef double (*Send)(id, SEL, long, double, long, double, long, long, long, long, long);
    for (int pass = 0; pass < 3; pass++) {
        double result = ((Send)objc_msgSend)(lazy, unknown, 1, 0.5, 2, 0.25, 4, 8, 16, 32, 64);
        CHECK(result == 127.75);
        CHECK(forwards == pass + 1);
        CHECK(forwarded_self == lazy && forwarded_sel == unknown);
    }
    // Through the IMP as well, and for a class as receiver.
    CHECK(((Send)forwardImp)(lazy, unknown, 1, 1, 1, 1, 1, 1, 1, 1, 1) == 9.0);
    CHECK(forwards == 4);
    SEL classUnknown = sel_registerName("noClassMethod");
    CHECK(((Send)objc_msgSend)([LazyChild class], classUnknown, 0, 0, 0, 0, 0, 0, 0, 0, 3) == 3.0);
    CHECK(forwarded_self == (id)[LazyChild class] && forwarded_sel == classUnknown);
    // Super sends forward too.
    struct objc_super sup = { child, [Lazy class] };
    CHECK(((double (*)(struct objc_super *, SEL, long, double, long, double, long, long, long, long, long))objc_msgSendSuper)
              (&sup, unknown, 2, 2, 2, 2, 2, 2, 2, 2, 2) == 18.0);
    CHECK(forwarded_self == child);
    CHECK(forwards == 6);

    // Methods that exist are not forwarded.
    CHECK([lazy class] == [Lazy class]);
    CHECK(forwards == 6);

    [child release];
    [lazy release];
    return done("forwarding");
}
