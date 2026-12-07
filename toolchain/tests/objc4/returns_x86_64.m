// SPDX-License-Identifier: Apache-2.0
// The entry points of the messenger that x86_64 has and aarch64 has not: a structure returned
// in memory (objc_msgSend_stret and its super, lookup and method_invoke forms), a long double
// returned in the x87 register (objc_msgSend_fpret) and a complex long double in two of them
// (objc_msgSend_fp2ret), and the objc_msgLookup family. Each is called as compiled code calls
// it, through the lookup that fills the cache and again from the cache; a message to nil
// returns zero in its own convention; and a message no method answers reaches the forward
// handler of its convention (the struct-return handler for a structure in memory) with every
// argument, through each of these entry points and through _objc_msgForward_stret.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <objc/objc-abi.h>
#include "check.h"

#if !defined(__x86_64__)
#error this program is for x86_64
#endif

typedef struct { long a, b, c, d, e; } Big;   // returned in memory: its address comes first

// lookup-x86_64.S
extern IMP call_msgLookup(id self, SEL op);
extern IMP call_msgLookup_fpret(id self, SEL op);
extern IMP call_msgLookup_fp2ret(id self, SEL op);
extern IMP call_msgLookup_stret(Big *result, id self, SEL op);
extern IMP call_msgLookupSuper2(struct objc_super *super, SEL op);
extern IMP call_msgLookupSuper2_stret(Big *result, struct objc_super *super, SEL op);
extern unsigned char lookup_zero_flag;

@interface Shape : NSObject
- (Big)big:(long)seed :(double)scale :(long)a :(long)b :(long)c :(long)d;
- (long double)extended:(long double)x :(long)n;
- (long double _Complex)complex:(long double)re :(long double)im;
- (long)plain:(long)n;
@end

@implementation Shape
- (Big)big:(long)seed :(double)scale :(long)a :(long)b :(long)c :(long)d {
    Big r = { seed, (long)(seed * scale), a + b, c, d };
    return r;
}
- (long double)extended:(long double)x :(long)n { return x * n + 0.25L; }
- (long double _Complex)complex:(long double)re :(long double)im {
    long double _Complex z;
    __real__ z = re * 2;
    __imag__ z = im * 3;
    return z;
}
- (long)plain:(long)n { return n + 1; }
@end

@interface Square : Shape
@end
@implementation Square
- (Big)big:(long)seed :(double)scale :(long)a :(long)b :(long)c :(long)d {
    Big r = [super big:seed :scale :a :b :c :d];
    r.e += 1000;
    return r;
}
@end

@interface Tiny : Square
@end
@implementation Tiny
@end

static int big_is(Big r, long a, long b, long c, long d, long e) {
    return r.a == a && r.b == b && r.c == c && r.d == d && r.e == e;
}

typedef Big (*SendBig)(id, SEL, long, double, long, long, long, long);
typedef Big (*SuperBig)(struct objc_super *, SEL, long, double, long, long, long, long);
typedef long double (*SendExtended)(id, SEL, long double, long);
typedef long double _Complex (*SendComplex)(id, SEL, long double, long double);

// The forward handlers: what they are entered with is what the caller passed.
static int forwards, stret_forwards;
static id forwarded_self;
static SEL forwarded_sel;
static Big forward_stret_handler(id self, SEL _cmd, long seed, double scale, long a, long b, long c, long d) {
    stret_forwards++;
    forwarded_self = self;
    forwarded_sel = _cmd;
    Big r = { seed, (long)scale, a, b + c, d };
    return r;
}
static long double forward_handler(id self, SEL _cmd, long double x, long n) {
    forwards++;
    forwarded_self = self;
    forwarded_sel = _cmd;
    return x - n;
}
static long double _Complex forward_complex_handler(id self, SEL _cmd, long double re, long double im) {
    forwards++;
    forwarded_self = self;
    forwarded_sel = _cmd;
    long double _Complex z;
    __real__ z = re + 1;
    __imag__ z = im + 1;
    return z;
}

int main(void)
{
    Shape *shape = [[Shape alloc] init];
    Square *square = [[Square alloc] init];
    Tiny *tiny = [[Tiny alloc] init];
    SEL bigSel = @selector(big::::::), extendedSel = @selector(extended::), complexSel = @selector(complex::);

    // Twice each: the first send looks the method up, the second finds it in the cache.
    for (int pass = 0; pass < 2; pass++) {
        CHECK(big_is([shape big:3 :2.5 :1 :2 :7 :9], 3, 7, 3, 7, 9));
        CHECK(big_is(((SendBig)objc_msgSend_stret)(square, bigSel, 4, 2.0, 1, 1, 5, 6), 4, 8, 2, 5, 1006));
        CHECK([shape extended:1.5L :4] == 6.25L);
        CHECK(((SendExtended)objc_msgSend_fpret)(tiny, extendedSel, 0.5L, 3) == 1.75L);
        long double _Complex z = ((SendComplex)objc_msgSend_fp2ret)(shape, complexSel, 1.25L, -2.0L);
        CHECK(__real__ z == 2.5L && __imag__ z == -6.0L);
        z = [square complex:3 :4];
        CHECK(__real__ z == 6 && __imag__ z == 12);
    }

    // A message to nil: zero in the x87 registers; the address of the result back in rax and
    // the structure left as it was.
    Shape *none = nil;
    CHECK(((SendExtended)objc_msgSend_fpret)(none, extendedSel, 1, 1) == 0.0L);
    long double _Complex zero = ((SendComplex)objc_msgSend_fp2ret)(none, complexSel, 1, 1);
    CHECK(__real__ zero == 0 && __imag__ zero == 0);
    Big kept = { 1, 2, 3, 4, 5 };
    Big *returned = ((Big *(*)(Big *, id, SEL, long, double, long, long, long, long))objc_msgSend_stret)(&kept, none, bigSel, 9, 9, 9, 9, 9, 9);
    CHECK(returned == &kept && big_is(kept, 1, 2, 3, 4, 5));

    // Super sends of a structure: objc_msgSendSuper_stret searches the class named,
    // objc_msgSendSuper2_stret and objc_msgSendSuper2 its superclass.
    for (int pass = 0; pass < 2; pass++) {
        struct objc_super toShape = { tiny, [Shape class] };
        CHECK(big_is(((SuperBig)objc_msgSendSuper_stret)(&toShape, bigSel, 2, 1.0, 0, 0, 0, 0), 2, 2, 0, 0, 0));
        struct objc_super belowTiny = { tiny, [Tiny class] };
        CHECK(big_is(((SuperBig)objc_msgSendSuper2_stret)(&belowTiny, bigSel, 2, 1.0, 0, 0, 0, 0), 2, 2, 0, 0, 1000));
        struct objc_super belowSquare = { tiny, [Square class] };
        CHECK(big_is(((SuperBig)objc_msgSendSuper2_stret)(&belowSquare, bigSel, 2, 1.0, 0, 0, 0, 0), 2, 2, 0, 0, 0));
        CHECK(((long (*)(struct objc_super *, SEL, long))objc_msgSendSuper2)(&belowSquare, @selector(plain:), 41) == 42);
    }

    // method_invoke_stret calls the method's own implementation with its address first.
    Method bigMethod = class_getInstanceMethod([Square class], bigSel);
    CHECK(big_is(((Big (*)(id, Method, long, double, long, long, long, long))method_invoke_stret)(shape, bigMethod, 1, 3.0, 2, 2, 0, 0),
                 1, 3, 4, 0, 1000));

    // The objc_msgLookup family returns the implementation, and leaves the zero flag clear
    // for a normal and set for a structure in memory.
    Big unused;
    for (int pass = 0; pass < 2; pass++) {
        IMP expected = method_getImplementation(class_getInstanceMethod([Shape class], @selector(plain:)));
        CHECK(call_msgLookup(square, @selector(plain:)) == expected && !lookup_zero_flag);
        CHECK(call_msgLookup_fpret(tiny, extendedSel) == method_getImplementation(class_getInstanceMethod([Shape class], extendedSel)));
        CHECK(call_msgLookup_fp2ret(shape, complexSel) == method_getImplementation(class_getInstanceMethod([Shape class], complexSel)));
        CHECK(call_msgLookup_stret(&unused, tiny, bigSel) == method_getImplementation(bigMethod) && lookup_zero_flag);
        struct objc_super belowSquare = { tiny, [Square class] };
        CHECK(call_msgLookupSuper2(&belowSquare, @selector(plain:)) == expected);
        CHECK(call_msgLookupSuper2_stret(&unused, &belowSquare, bigSel)
              == method_getImplementation(class_getInstanceMethod([Shape class], bigSel)));
    }
    // For nil a lookup returns a function that returns zero in the convention asked for.
    IMP nilImp = call_msgLookup_fpret(nil, extendedSel);
    CHECK(nilImp != NULL && ((SendExtended)nilImp)(nil, extendedSel, 5, 5) == 0.0L);
    nilImp = call_msgLookup(nil, @selector(plain:));
    CHECK(nilImp != NULL && ((long (*)(id, SEL, long))nilImp)(nil, @selector(plain:), 5) == 0);

    // Forwarding, in each convention, from the lookup and from the cache, and through the
    // externally callable entry points.
    objc_setForwardHandler((void *)forward_handler, (void *)forward_stret_handler);
    SEL unknownBig = sel_registerName("unknownBig::::::");
    SEL unknownExtended = sel_registerName("unknownExtended::");
    for (int pass = 0; pass < 3; pass++) {
        Big r = ((SendBig)objc_msgSend_stret)(square, unknownBig, 8, 2.0, 3, 4, 5, 6);
        CHECK(big_is(r, 8, 2, 3, 9, 6) && stret_forwards == pass + 1);
        CHECK(forwarded_self == square && forwarded_sel == unknownBig);
        CHECK(((SendExtended)objc_msgSend_fpret)(tiny, unknownExtended, 10.5L, 3) == 7.5L && forwards == pass + 1);
        CHECK(forwarded_self == tiny && forwarded_sel == unknownExtended);
    }
    struct objc_super toShape = { square, [Shape class] };
    CHECK(big_is(((SuperBig)objc_msgSendSuper_stret)(&toShape, unknownBig, 1, 1.0, 1, 1, 1, 1), 1, 1, 1, 2, 1) && stret_forwards == 4);
    struct objc_super belowTiny = { tiny, [Tiny class] };
    CHECK(big_is(((SuperBig)objc_msgSendSuper2_stret)(&belowTiny, unknownBig, 2, 2.0, 2, 2, 2, 2), 2, 2, 2, 4, 2) && stret_forwards == 5);
    CHECK(forwarded_self == tiny);
    CHECK(class_getMethodImplementation_stret([Shape class], unknownBig) == (IMP)_objc_msgForward_stret);
    CHECK(big_is(((SendBig)_objc_msgForward_stret)(shape, unknownBig, 7, 7.0, 7, 7, 7, 7), 7, 7, 7, 14, 7) && stret_forwards == 6);
    CHECK(((SendExtended)_objc_msgForward)(shape, unknownExtended, 1.0L, 1) == 0.0L && forwards == 4);

    objc_setForwardHandler((void *)forward_complex_handler, (void *)forward_stret_handler);
    SEL unknownComplex = sel_registerName("unknownComplex::");
    for (int pass = 0; pass < 2; pass++) {
        long double _Complex w = ((SendComplex)objc_msgSend_fp2ret)(shape, unknownComplex, 1.5L, 2.5L);
        CHECK(__real__ w == 2.5L && __imag__ w == 3.5L && forwards == 5 + pass);
    }

    [tiny release];
    [square release];
    [shape release];
    return done("returns_x86_64");
}
