// SPDX-License-Identifier: Apache-2.0
// Keep the literal in its original storage until Swift has inspected its class
// (docs/spec/Foundation/BlockClasses.md, D4 and D6).

#import "Helpers.h"
#import <objc/runtime.h>

static int (^const globalBlock)(void) = ^{ return 0; };

BOOL FRInspectBlock(BOOL capturing, void (^inspect)(Class, NSObject *)) {
    int (^literal)(void) = capturing ? ^{ return (int)capturing; } : globalBlock;
    inspect([literal class], (NSObject *)literal);
    id copy = [literal copy];
    inspect([copy class], copy);
    BOOL same = copy == literal;
    [copy release];
    return same;
}

typedef struct {
    long first, second, third;
} FRBlockResult;

static IMP makeBlockIMP(NSObject *expectedReceiver, long captured) {
    return imp_implementationWithBlock(^(NSObject *receiver, long argument, double fraction) {
        return (FRBlockResult){receiver == expectedReceiver, captured + argument, (long)(fraction * 2)};
    });
}

void FRCheckBlockIMPs(void (^check)(BOOL, const char *)) {
    NSObject *receiver = [NSObject new];
    IMP imp = makeBlockIMP(receiver, 17);
    SEL selector = @selector(description);
    FRBlockResult result = ((FRBlockResult (*)(id, SEL, long, double))imp)(receiver, selector, 25, 1.5);
    check(result.first == 1 && result.second == 42 && result.third == 3,
          "the copied block receives self and its arguments and returns a large struct");
    FRBlockResult (^block)(NSObject *, long, double) = imp_getBlock(imp);
    check(block != nil, "the IMP retains a recoverable block");
    check(imp_removeBlock(imp), "removing the IMP succeeds");
    check(imp_getBlock(imp) == nil, "the removed IMP has no block");
    check(!imp_removeBlock(imp), "removing the IMP twice fails");
    [receiver release];
}
