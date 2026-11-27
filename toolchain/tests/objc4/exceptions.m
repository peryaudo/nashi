// SPDX-License-Identifier: Apache-2.0
// Exceptions (without ARC): @throw reaches the nearest @catch whose class the object is an
// instance of, @catch (id) takes any object, @finally runs on both ways out, an exception
// passes through the runtime's own frames (a method called for the first time, +initialize,
// the forward handler) and through C frames, and an exception nobody catches reaches the
// handler set for it before the process aborts (the mode "uncaught", run separately).

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <objc/objc-internal.h>
#include <objc/objc-exception.h>
#include "check.h"

static int deallocated;

@interface Problem : NSObject {
@public
    int code;
}
@end
@implementation Problem
- (void)dealloc { deallocated++; [super dealloc]; }
@end
@interface SmallProblem : Problem
@end
@implementation SmallProblem
@end
@interface Unrelated : NSObject
@end
@implementation Unrelated
@end

static Problem *problem(Class cls, int code) { Problem *p = [[[cls alloc] init] autorelease]; p->code = code; return p; }

@interface Thrower : NSObject
- (int)throwFromMethod:(int)code;
@end
@implementation Thrower
- (int)throwFromMethod:(int)code { @throw problem([Problem class], code); }
@end

@interface ThrowsInInitialize : NSObject
+ (int)value;
@end
@implementation ThrowsInInitialize
+ (void)initialize { @throw problem([SmallProblem class], 77); }
+ (int)value { return 5; }
@end

static void forward_throws(id self, SEL _cmd) { @throw problem([Problem class], 88); }

static int cleanups;
__attribute__((noinline)) static void c_frame(int depth, int code)
{
    // A frame with a cleanup of its own between the throw and the catch.
    @try {
        if (depth == 0) @throw problem([SmallProblem class], code);
        c_frame(depth - 1, code);
    } @finally {
        cleanups++;
    }
}

static void uncaught(id exception)
{
    printf("uncaught handler: %s %d\n", object_getClassName(exception), ((Problem *)exception)->code);
    fflush(stdout);
}

int main(int argc, char **argv)
{
    if (argc > 1 && strcmp(argv[1], "uncaught") == 0) {
        objc_setUncaughtExceptionHandler(uncaught);
        printf("throwing\n");
        fflush(stdout);
        @throw problem([SmallProblem class], 99);
    }

    void *pool = objc_autoreleasePoolPush();
    int caught = 0, finals = 0;

    // The class of the @catch decides.
    @try { @throw problem([Problem class], 1); }
    @catch (Unrelated *e) { caught = -1; }
    @catch (SmallProblem *e) { caught = -2; }
    @catch (Problem *e) { caught = e->code; }
    @catch (id e) { caught = -3; }
    @finally { finals++; }
    CHECK(caught == 1 && finals == 1);

    // A subclass instance is caught as its superclass, by the first clause that fits.
    @try { @throw problem([SmallProblem class], 2); }
    @catch (Problem *e) { caught = e->code; }
    @catch (SmallProblem *e) { caught = -1; }
    CHECK(caught == 2);

    // @catch (id) takes anything.
    @try { @throw [[[Unrelated alloc] init] autorelease]; }
    @catch (Problem *e) { caught = -1; }
    @catch (id e) { caught = (object_getClass(e) == [Unrelated class]) ? 3 : -2; }
    CHECK(caught == 3);

    // No exception: the body and @finally run, no @catch does.
    @try { caught = 4; }
    @catch (id e) { caught = -1; }
    @finally { finals++; }
    CHECK(caught == 4 && finals == 2);

    // An inner @try that does not fit lets the exception out to the outer one, after its @finally.
    int inner_final = 0;
    @try {
        @try { @throw problem([Problem class], 5); }
        @catch (Unrelated *e) { caught = -1; }
        @finally { inner_final = 1; }
        caught = -2;
    }
    @catch (Problem *e) { caught = inner_final ? e->code : -3; }
    CHECK(caught == 5);

    // Rethrown from a @catch.
    @try {
        @try { @throw problem([SmallProblem class], 6); }
        @catch (Problem *e) { e->code += 100; @throw; }
    }
    @catch (SmallProblem *e) { caught = e->code; }
    CHECK(caught == 106);

    // Through frames with cleanups.
    @try { c_frame(5, 7); caught = -1; }
    @catch (Problem *e) { caught = e->code; }
    CHECK(caught == 7 && cleanups == 6);

    // Out of a method, on its first send (through the lookup) and on a later one (from the cache).
    Thrower *thrower = [[[Thrower alloc] init] autorelease];
    for (int pass = 0; pass < 2; pass++) {
        @try { caught = [thrower throwFromMethod:8 + pass]; }
        @catch (Problem *e) { caught = e->code; }
        CHECK(caught == 8 + pass);
    }

    // Out of +initialize, which the first message runs inside the runtime.
    @try { caught = [ThrowsInInitialize value]; }
    @catch (SmallProblem *e) { caught = e->code; }
    CHECK(caught == 77);
    // The class counts as initialized afterwards.
    CHECK([ThrowsInInitialize value] == 5);

    // Out of the forward handler.
    objc_setForwardHandler((void *)forward_throws, (void *)forward_throws);
    @try { ((void (*)(id, SEL))objc_msgSend)(thrower, sel_registerName("notThere")); caught = -1; }
    @catch (Problem *e) { caught = e->code; }
    CHECK(caught == 88);

    // objc_exception_throw is what @throw compiles to.
    @try { objc_exception_throw(problem([Problem class], 9)); }
    @catch (Problem *e) { caught = e->code; }
    CHECK(caught == 9);

    // An exception object lives as long as its handler runs and is released like any other.
    CHECK(deallocated == 0);
    objc_autoreleasePoolPop(pool);
    CHECK(deallocated == 10);  // every Problem thrown above, and none twice

    // Many times over.
    int total = 0;
    for (int i = 0; i < 2000; i++) {
        pool = objc_autoreleasePoolPush();
        @try { c_frame(3, i); }
        @catch (SmallProblem *e) { total += (e->code == i); }
        objc_autoreleasePoolPop(pool);
    }
    CHECK(total == 2000 && deallocated == 2010);

    return done("exceptions");
}
