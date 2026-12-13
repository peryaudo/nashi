// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Root, under automatic reference counting.

#import "Helpers.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static long checks;

void FRCheck(int holds, const char *what, const char *file, int line) {
    checks += 1;
    if (!holds) {
        printf("FAILED (%s:%d): %s\n", file, line, what);
        fflush(stdout);
    }
}

long FRChecks(void) {
    return checks;
}

@implementation FRNote
- (id)copyWithZone:(NSZone *)zone {
    FRNote *copy = [[FRNote alloc] init];
    copy.number = self.number;
    return copy;
}
- (id)mutableCopyWithZone:(NSZone *)zone {
    FRNote *copy = [[FRNote alloc] init];
    copy.number = self.number;
    copy.mutableKind = YES;
    return copy;
}
@end

@implementation FRCalculator
- (long)sum:(long)a :(long)b :(long)c :(long)d :(long)e :(long)f :(long)g :(long)h :(long)i {
    return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f + 7 * g + 8 * h + 9 * i;
}
- (double)mix:(double)a :(long)b :(double)c :(double)d :(double)e :(double)f :(double)g :(double)h :(double)i :(double)j {
    return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f + 7 * g + 8 * h + 9 * i + 10 * j;
}
- (FRBox)boxWithTag:(long)tag scale:(double)scale {
    return (FRBox){ scale, 2 * scale, 3 * scale, 4 * scale, tag };
}
@end

@implementation FRProxy
- (id)forwardingTargetForSelector:(SEL)aSelector {
    return self.target;
}
@end

// A class whose own methodSignatureForSelector: asks for the full forwarding of a message.
@interface FRSigned : NSObject
@end

@implementation FRSigned
- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
    return nil;
}
@end

long FRSendSum(id receiver) {
    return [(id<FRArithmetic>)receiver sum:1 :2 :3 :4 :5 :6 :7 :8 :9];
}

double FRSendMix(id receiver) {
    return [(id<FRArithmetic>)receiver mix:0.5 :2 :1.5 :2.5 :3.5 :4.5 :5.5 :6.5 :7.5 :8.5];
}

FRBox FRSendBox(id receiver) {
    return [(id<FRArithmetic>)receiver boxWithTag:77 scale:1.25];
}

// A long double argument and result: on x86_64 the argument goes on the stack and the result
// comes back in the x87 register (objc_msgSend_fpret); on aarch64 both are in vector registers.
// Swift has no such type on every architecture, so the protocol is this file's alone.
@protocol FRExtended
- (long double)extended:(long double)a times:(long)b;
@end

@interface FRCalculator (FRExtended) <FRExtended>
@end

@implementation FRCalculator (FRExtended)
- (long double)extended:(long double)a times:(long)b {
    return a * b + 0.25L;
}
@end

static long double FRSendExtended(id receiver) {
    return [(id<FRExtended>)receiver extended:1.5L times:4];
}

// Whether a string holds exactly the characters of a C string of ASCII.
static BOOL FRSame(NSString *string, const char *expected) {
    if (string == nil || [string length] != strlen(expected)) {
        return NO;
    }
    for (NSUInteger index = 0; index < [string length]; index++) {
        if ([string characterAtIndex:index] != (unichar)expected[index]) {
            return NO;
        }
    }
    return YES;
}

void FRObjectiveCChecks(void) {
    NSObject *plain = [[NSObject alloc] init];
    FRNote *described = [[FRNote alloc] init];
    char expected[2][64];
    snprintf(expected[0], sizeof expected[0], "<NSObject: %p>", (__bridge void *)plain);
    snprintf(expected[1], sizeof expected[1], "<FRNote: %p>", (__bridge void *)described);
    CHECK(FRSame([plain description], expected[0]) && FRSame([described description], expected[1]), "an instance is described by the name of its class and its address");
    CHECK(FRSame([plain debugDescription], expected[0]) && FRSame([described debugDescription], expected[1]), "and its debugDescription is the same");
    CHECK(FRSame([NSObject description], "NSObject") && FRSame([FRNote description], "FRNote"), "the class description is its name");
    CHECK(FRSame([NSObject debugDescription], "NSObject") && FRSame([FRNote debugDescription], "FRNote"), "the class debug description is its name");
    FRNote *note = [[FRNote alloc] init];
    note.number = 12;
    FRNote *copy = [note copy];
    FRNote *mutable = [note mutableCopy];
    CHECK(copy != note && copy.number == 12 && !copy.mutableKind, "copy sends copyWithZone:");
    CHECK(mutable != note && mutable.number == 12 && mutable.mutableKind, "mutableCopy sends mutableCopyWithZone:");
    CHECK([note conformsToProtocol:@protocol(NSCopying)] && [FRNote conformsToProtocol:@protocol(NSMutableCopying)] && ![NSObject conformsToProtocol:@protocol(NSCopying)],
          "the copying protocols are protocols of the runtime");
    CHECK([NSObject copy] == [NSObject class] && [FRNote mutableCopy] == [FRNote class], "a class is its own copy");

    FRCalculator *calculator = [[FRCalculator alloc] init];
    FRProxy *proxy = [[FRProxy alloc] init];
    proxy.target = calculator;
    long sum = 1 + 4 + 9 + 16 + 25 + 36 + 49 + 64 + 81;
    double mix = 0.5 + 4 + 4.5 + 10 + 17.5 + 27 + 38.5 + 52 + 67.5 + 85;
    CHECK(FRSendSum(calculator) == sum && FRSendMix(calculator) == mix, "the methods themselves");
    CHECK(FRSendSum(proxy) == sum, "a forwarded message keeps its integer arguments, those on the stack too");
    CHECK(FRSendMix(proxy) == mix, "and its floating-point arguments");
    FRBox box = FRSendBox(proxy);
    CHECK(box.x == 1.25 && box.y == 2.5 && box.width == 3.75 && box.height == 5 && box.tag == 77, "and brings back a result in memory");
    CHECK(FRSendExtended(calculator) == 6.25L && FRSendExtended(proxy) == 6.25L, "and a long double argument and result");
    FRProxy *outer = [[FRProxy alloc] init];
    outer.target = proxy;
    CHECK(FRSendSum(outer) == sum, "a target may forward in its turn");
    CHECK(![proxy respondsToSelector:@selector(boxWithTag:scale:)] && [proxy forwardingTargetForSelector:@selector(self)] == calculator, "forwarding adds no method to the receiver");
}

void FRReach(const char *what) {
    NSObject *object = [[NSObject alloc] init];
    fflush(stdout);
    if (strcmp(what, "methodSignature") == 0) {
        (void)[object methodSignatureForSelector:@selector(init)];
    } else if (strcmp(what, "instanceMethodSignature") == 0) {
        (void)[NSObject instanceMethodSignatureForSelector:@selector(init)];
    } else if (strcmp(what, "forwardInvocation") == 0) {
        FRSendSum([[FRSigned alloc] init]);
    } else if (strcmp(what, "unrecognized") == 0) {
        FRSendSum(object);
    } else if (strcmp(what, "unrecognized-class") == 0) {
        FRSendSum([NSObject class]);
    } else if (strcmp(what, "no-target") == 0) {
        FRSendSum([[FRProxy alloc] init]);
    }
    printf("returned from %s\n", what);
    fflush(stdout);
    exit(0);
}
