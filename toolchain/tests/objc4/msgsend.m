// SPDX-License-Identifier: Apache-2.0
// Message send: every argument register and the stack reach the method on the first send
// (through the lookup that fills the cache) and on later sends (from the cache); results come
// back in the integer, floating-point and indirect-result registers; a message to nil returns
// zero; super sends, class methods, tagged pointers, method_invoke and a cache that grows over
// hundreds of selectors all find the right method, and a changed method is found again.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <objc/objc-internal.h>
#include "check.h"

typedef struct { long a, b, c, d, e; } Big;         // returned through the indirect-result register
typedef struct { double x, y, z, w; } Quad;          // returned in four floating-point registers
typedef struct { long first; long second; } Pair;   // returned in two integer registers

@interface Base : NSObject
- (long)ints:(long)a :(long)b :(long)c :(long)d :(long)e :(long)f :(long)g :(long)h :(long)i;
- (double)doubles:(double)a :(double)b :(double)c :(double)d :(double)e :(double)f :(double)g :(double)h :(double)i;
- (double)mixed:(int)a :(double)b :(long)c :(float)d :(char)e :(double)f;
- (Big)big:(long)seed;
- (Quad)quad:(double)seed;
- (Pair)pair:(long)seed;
- (long double)longDouble;
- (int)level;
- (int)plain;
+ (int)level;
@end

@implementation Base
- (long)ints:(long)a :(long)b :(long)c :(long)d :(long)e :(long)f :(long)g :(long)h :(long)i {
    return a + 10*b + 100*c + 1000*d + 10000*e + 100000*f + 1000000*g + 10000000*h + 100000000*i;
}
- (double)doubles:(double)a :(double)b :(double)c :(double)d :(double)e :(double)f :(double)g :(double)h :(double)i {
    return a + 2*b + 4*c + 8*d + 16*e + 32*f + 64*g + 128*h + 256*i;
}
- (double)mixed:(int)a :(double)b :(long)c :(float)d :(char)e :(double)f { return a + b * c + d + e + f; }
- (Big)big:(long)seed { Big r = { seed, seed + 1, seed + 2, seed + 3, seed + 4 }; return r; }
- (Quad)quad:(double)seed { Quad r = { seed, seed * 2, seed * 3, seed * 4 }; return r; }
- (Pair)pair:(long)seed { Pair r = { seed, -seed }; return r; }
- (long double)longDouble { return 1.5L; }
- (int)level { return 1; }
- (int)plain { return 11; }
+ (int)level { return 100; }
@end

@interface Middle : Base
@end
@implementation Middle
- (int)level { return [super level] + 10; }
+ (int)level { return [super level] + 1000; }
@end

@interface Leaf : Middle
@end
@implementation Leaf
- (int)level { return [super level] + 100; }
@end

// The class of the tagged pointers of this test.
@interface Tagged : NSObject
- (long)payload;
- (long)add:(long)n;
@end
@implementation Tagged
- (long)payload { return (long)_objc_getTaggedPointerValue((__bridge void *)self); }
- (long)add:(long)n { return [self payload] + n; }
@end
@interface TaggedExt : NSObject
- (long)payload;
@end
@implementation TaggedExt
- (long)payload { return (long)_objc_getTaggedPointerValue((__bridge void *)self) + 5; }
@end

static long numbered(id self, SEL _cmd) {
    // "m<number>": the selector tells which method this is.
    return atol(sel_getName(_cmd) + 1);
}
static int replaced_plain(id self, SEL _cmd) { return 22; }
static int other_plain(id self, SEL _cmd) { return 33; }

int main(void)
{
    Base *base = [[Base alloc] init];

    // Twice each: the first send looks the method up, the second finds it in the cache.
    for (int pass = 0; pass < 2; pass++) {
        CHECK([base ints:1 :2 :3 :4 :5 :6 :7 :8 :9] == 987654321L);
        CHECK([base doubles:1 :1 :1 :1 :1 :1 :1 :1 :1] == 511.0);
        CHECK([base doubles:0.5 :0 :0 :0 :0 :0 :0 :0.25 :2] == 0.5 + 32 + 512);
        CHECK([base mixed:1 :2.5 :4 :0.5f :3 :100.25] == 1 + 10.0 + 0.5 + 3 + 100.25);
        Big big = [base big:40];
        CHECK(big.a == 40 && big.b == 41 && big.c == 42 && big.d == 43 && big.e == 44);
        Quad quad = [base quad:1.5];
        CHECK(quad.x == 1.5 && quad.y == 3.0 && quad.z == 4.5 && quad.w == 6.0);
        Pair pair = [base pair:77];
        CHECK(pair.first == 77 && pair.second == -77);
        CHECK([base longDouble] == 1.5L);
    }

    // A message to nil returns zero in every result register.
    Base *none = nil;
    CHECK([none ints:1 :2 :3 :4 :5 :6 :7 :8 :9] == 0);
    CHECK([none doubles:1 :2 :3 :4 :5 :6 :7 :8 :9] == 0.0);
    CHECK([none longDouble] == 0.0L);
    CHECK([none self] == nil);
    Quad zeroQuad = [none quad:9];
    CHECK(zeroQuad.x == 0 && zeroQuad.y == 0 && zeroQuad.z == 0 && zeroQuad.w == 0);
    Pair zeroPair = [none pair:9];
    CHECK(zeroPair.first == 0 && zeroPair.second == 0);

    // Super sends walk the hierarchy, for instances and for classes.
    Leaf *leaf = [[Leaf alloc] init];
    for (int pass = 0; pass < 2; pass++) {
        CHECK([leaf level] == 111);
        CHECK([Leaf level] == 1100);
        CHECK([Middle level] == 1100);
        CHECK([Base level] == 100);
        CHECK([leaf plain] == 11);  // inherited through two classes
    }
    // objc_msgSendSuper names the class to search directly.
    struct objc_super toBase = { leaf, [Base class] };
    CHECK(((int (*)(struct objc_super *, SEL))objc_msgSendSuper)(&toBase, @selector(level)) == 1);
    struct objc_super toMiddle = { leaf, [Middle class] };
    CHECK(((int (*)(struct objc_super *, SEL))objc_msgSendSuper)(&toMiddle, @selector(level)) == 11);

    // The untyped entry point with explicit casts, as compiled code calls it.
    CHECK(((long (*)(id, SEL, long, long, long, long, long, long, long, long, long))objc_msgSend)
              (base, @selector(ints:::::::::), 9, 8, 7, 6, 5, 4, 3, 2, 1) == 123456789L);
    CHECK(((int (*)(id, SEL))objc_msgSend)([Middle class], @selector(level)) == 1100);

    // method_invoke and the IMP of a method call the same code.
    Method ints = class_getInstanceMethod([Base class], @selector(ints:::::::::));
    CHECK(((long (*)(id, Method, long, long, long, long, long, long, long, long, long))method_invoke)
              (base, ints, 1, 1, 1, 1, 1, 1, 1, 1, 1) == 111111111L);
    IMP imp = [base methodForSelector:@selector(pair:)];
    CHECK(imp == method_getImplementation(class_getInstanceMethod([Base class], @selector(pair:))));
    CHECK(((Pair (*)(id, SEL, long))imp)(base, @selector(pair:), 5).second == -5);
    CHECK(class_getMethodImplementation([Leaf class], @selector(level))
          == method_getImplementation(class_getInstanceMethod([Leaf class], @selector(level))));

    // A cache that grows: 600 methods added at run time, each sent three times in two orders.
    enum { N = 600 };
    Class many = objc_allocateClassPair([Base class], "Many", 0);
    objc_registerClassPair(many);
    id manyObject = [[many alloc] init];
    SEL sels[N];
    for (int i = 0; i < N; i++) {
        char name[16];
        snprintf(name, sizeof(name), "m%d", i);
        sels[i] = sel_registerName(name);
        CHECK(class_addMethod(many, sels[i], (IMP)numbered, "l@:"));
        // Sent as soon as it exists, while the cache already holds the earlier ones.
        CHECK(((long (*)(id, SEL))objc_msgSend)(manyObject, sels[i]) == i);
    }
    long wrong = 0;
    for (int i = N - 1; i >= 0; i--) wrong += ((long (*)(id, SEL))objc_msgSend)(manyObject, sels[i]) != i;
    for (int i = 0; i < N; i++) wrong += ((long (*)(id, SEL))objc_msgSend)(manyObject, sels[i]) != i;
    CHECK(wrong == 0);
    CHECK([manyObject plain] == 11 && [manyObject ints:1 :0 :0 :0 :0 :0 :0 :0 :2] == 200000001L);

    // A method changed after it was cached is found in its new form, in subclasses too.
    CHECK([leaf plain] == 11 && [base plain] == 11);
    IMP old = class_replaceMethod([Base class], @selector(plain), (IMP)replaced_plain, "i@:");
    CHECK(old != NULL);
    CHECK([leaf plain] == 22 && [base plain] == 22 && [manyObject plain] == 22);
    CHECK(class_addMethod([Middle class], @selector(plain), (IMP)other_plain, "i@:"));
    CHECK([leaf plain] == 33 && [base plain] == 22);
    method_exchangeImplementations(class_getInstanceMethod([Base class], @selector(plain)),
                                   class_getInstanceMethod([Middle class], @selector(plain)));
    CHECK([leaf plain] == 22 && [base plain] == 33);
    method_setImplementation(class_getInstanceMethod([Base class], @selector(plain)), old);
    CHECK([base plain] == 11 && [manyObject plain] == 11);

    // Tagged pointers: the class comes from the tag, the payload from the pointer.
    CHECK(_objc_taggedPointersEnabled());
    _objc_registerTaggedPointerClass(OBJC_TAG_NSString, [Tagged class]);
    _objc_registerTaggedPointerClass(OBJC_TAG_First52BitPayload, [TaggedExt class]);
    void *taggedPointer = _objc_makeTaggedPointer(OBJC_TAG_NSString, 12345);
    CHECK(_objc_isTaggedPointer(taggedPointer));
    CHECK(!_objc_isTaggedPointer((__bridge void *)base));
    CHECK(_objc_getClassForTag(OBJC_TAG_NSString) == [Tagged class]);
    id tagged = (__bridge id)taggedPointer;
    CHECK(object_getClass(tagged) == [Tagged class]);
    for (int pass = 0; pass < 2; pass++) {
        CHECK([tagged payload] == 12345);
        CHECK([tagged add:55] == 12400);
        CHECK([tagged class] == [Tagged class]);
        CHECK([tagged respondsToSelector:@selector(add:)]);
    }
    CHECK([tagged retain] == tagged);  // reference counting leaves a tagged pointer alone
    [tagged release];
    id extended = (__bridge id)_objc_makeTaggedPointer(OBJC_TAG_First52BitPayload, 70);
    CHECK(_objc_isTaggedPointer((__bridge void *)extended));
    CHECK(object_getClass(extended) == [TaggedExt class]);
    CHECK([extended payload] == 75 && [extended payload] == 75);

    [manyObject release];
    [leaf release];
    [base release];
    return done("msgsend");
}
