// SPDX-License-Identifier: Apache-2.0
// Blocks under ARC, where the compiler alone decides when a block is copied and released:
// a method keeps a block it was passed in a strong instance variable and calls it after the
// frame that made it is gone; an object a block captures lives exactly as long as the block;
// a weakly captured object is not kept; a block is returned from a method, kept in a variable
// of type id, captured by another block, sent as the argument of performSelector:withObject:,
// and referred to weakly.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include "blocks.h"
#include "check.h"

static atomic_int deallocated;

@interface Counted : NSObject
@property (nonatomic) int value;
@end
@implementation Counted
- (void)dealloc { atomic_fetch_add(&deallocated, 1); }
@end

typedef int (^IntBlock)(int);

@interface Button : NSObject
@property (nonatomic, copy) IntBlock action;
- (void)onPress:(IntBlock)handler;
- (int)press:(int)argument;
- (IntBlock)multiplier:(int)factor of:(Counted *)object;
- (id)run:(id)block;
@end
@implementation Button {
    IntBlock handler_;
}
- (void)onPress:(IntBlock)handler { handler_ = handler; }
- (int)press:(int)argument { return handler_(argument); }
- (IntBlock)multiplier:(int)factor of:(Counted *)object { return ^(int x) { return x * factor + object.value; }; }
- (id)run:(id)block { return ((IntBlock)block)(5) == 27 ? block : nil; }
@end

__attribute__((noinline)) static void install(Button *button, int amount)
{
    Counted *object = [[Counted alloc] init];
    object.value = amount;
    [button onPress:^(int x) { return x + object.value; }];
}

__attribute__((noinline)) static int overwrite_stack(int seed)
{
    volatile int filler[256];
    for (int i = 0; i < 256; i++) filler[i] = seed + i;
    return filler[seed & 255];
}

__attribute__((noinline)) static IntBlock weakly(Counted *object)
{
    __weak Counted *weak = object;
    return ^(int x) { Counted *strong = weak; return strong ? x + strong.value : -1; };
}

int main(void)
{
    // A method keeps the block it was passed; the block keeps the object it captured.
    Button *button = [[Button alloc] init];
    install(button, 40);
    CHECK(overwrite_stack(5) == 10);
    CHECK(atomic_load(&deallocated) == 0);
    CHECK([button press:2] == 42);
    install(button, 50);
    CHECK(atomic_load(&deallocated) == 1);
    CHECK(overwrite_stack(6) == 12);
    CHECK([button press:2] == 52);
    [button onPress:nil];
    CHECK(atomic_load(&deallocated) == 2);

    // A property declared copy, and the owner's deallocation.
    @autoreleasepool {
        Button *other = [[Button alloc] init];
        Counted *object = [[Counted alloc] init];
        object.value = 1;
        IntBlock made = ^(int x) { return x + object.value; };
        other.action = made;
        made = nil;
        object = nil;
        CHECK(atomic_load(&deallocated) == 2);
        CHECK(other.action(1) == 2);
        CHECK(object_getClass(other.action) == (__bridge Class)(void *)_NSConcreteMallocBlock);
        other = nil;
    }
    CHECK(atomic_load(&deallocated) == 3);

    // A block returned from a method.
    @autoreleasepool {
        Counted *object = [[Counted alloc] init];
        object.value = 2;
        IntBlock times = [button multiplier:5 of:object];
        object = nil;
        CHECK(overwrite_stack(7) == 14);
        CHECK(times(2) == 12);
        CHECK(atomic_load(&deallocated) == 3);

        // As an object: in a variable of type id, as a message's argument, in another block.
        id anything = times;
        CHECK([anything isKindOfClass:objc_getClass("NSBlock")]);

        // Compare an escaped block and its copy with Foundation/BlockClasses N2 and N3.
        Class cls = object_getClass(anything);
        CHECK(cls == (__bridge Class)(void *)_NSConcreteMallocBlock);
        CHECK_STR(class_getName(cls), "__NSMallocBlock__");
        id copied = [anything copy];
        CHECK(copied == anything);
        CHECK([copied class] == cls);
        Class base = [cls superclass];
        CHECK(base == objc_getClass("NSBlock"));
        CHECK([base superclass] == [NSObject class]);
        CHECK([[base superclass] superclass] == Nil);
        copied = nil;

        id back = [button performSelector:@selector(run:) withObject:anything];
        CHECK(back == anything);
        IntBlock twice = ^(int x) { return times(times(x)); };
        times = nil;
        anything = nil;
        back = nil;
        IntBlock kept = [twice copy];
        twice = nil;
        CHECK(kept(2) == 62);
        CHECK(atomic_load(&deallocated) == 3);
        kept = nil;
    }
    CHECK(atomic_load(&deallocated) == 4);

    // A weakly captured object is not kept by the block.
    @autoreleasepool {
        Counted *object = [[Counted alloc] init];
        object.value = 9;
        IntBlock block = weakly(object);
        CHECK(block(1) == 10);
        object = nil;
        CHECK(atomic_load(&deallocated) == 5);
        CHECK(block(1) == -1);
    }

    // A weak reference to a block.
    __weak IntBlock weak;
    @autoreleasepool {
        Counted *object = [[Counted alloc] init];
        object.value = 3;
        IntBlock strong = [^(int x) { return x - object.value; } copy];
        object = nil;
        weak = strong;
        IntBlock loaded = weak;
        CHECK(loaded == strong);
        CHECK(loaded(4) == 1);
        strong = nil;
        CHECK(weak != nil);
        CHECK(atomic_load(&deallocated) == 5);
        loaded = nil;
    }
    CHECK(weak == nil);
    CHECK(atomic_load(&deallocated) == 6);

    // A block without captures.
    [button onPress:^(int x) { return -x; }];
    CHECK([button press:3] == -3);
    button = nil;
    return done("blocks_arc");
}
