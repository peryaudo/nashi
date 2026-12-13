// SPDX-License-Identifier: Apache-2.0
// Blocks as objects of the runtime (without ARC), with the Blocks runtime of the toolchain in
// the process: a block of each kind is an instance of a class below NSBlock; a copy moves a
// block to the heap once and counts after that; the last release frees it and releases what
// it captured, exactly once; retain, release, copy and autorelease sent as messages and
// through the functions compiled code uses do the same; a method keeps a block it was passed
// past the frame that made it; weak references and associated objects follow a block's life.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/objc-internal.h>
#include <objc/objc-abi.h>
#include <pthread.h>
#include "blocks.h"
#include "check.h"

static atomic_int deallocated;

@interface Counted : NSObject {
@public
    int value;
}
@end
@implementation Counted
- (void)dealloc { atomic_fetch_add(&deallocated, 1); [super dealloc]; }
@end

typedef int (^IntBlock)(int);

static IntBlock const fileScope = ^(int x) { return -x; };

@interface Keeper : NSObject {
    IntBlock kept;
    int base;
}
- (void)keep:(IntBlock)block base:(int)value;
- (int)call:(IntBlock)block with:(int)argument;
- (int)fire:(int)argument;
- (IntBlock)adder:(int)amount;
@end
@implementation Keeper
- (void)keep:(IntBlock)block base:(int)value { [kept release]; kept = [block copy]; base = value; }
- (int)call:(IntBlock)block with:(int)argument { return block(argument); }
- (int)fire:(int)argument { return kept(argument) + base; }
- (IntBlock)adder:(int)amount { return [[^(int x) { return x + amount; } copy] autorelease]; }
- (void)dealloc { [kept release]; [super dealloc]; }
@end

// A frame that makes a block on its stack and hands it to a method.
__attribute__((noinline)) static void give(Keeper *keeper, Counted *object, int factor)
{
    [keeper keep:^(int x) { return x * factor + object->value; } base:1000];
}

__attribute__((noinline)) static int overwrite_stack(int seed)
{
    volatile int filler[256];
    for (int i = 0; i < 256; i++) filler[i] = seed + i;
    return filler[seed & 255];
}

// A block counts to 32767 and stays at that; each thread holds a few references at a time.
enum { THREADS = 8, ROUNDS = 200000, HELD = 100 };
static void *hammer(void *arg)
{
    id block = arg;
    for (int i = 0; i < HELD; i++) objc_retain(block);
    for (int i = 0; i < ROUNDS; i++) { objc_retain(block); [block retain]; objc_release(block); [block release]; }
    for (int i = 0; i < HELD; i++) [block release];
    return NULL;
}

// Walk with +superclass as in Foundation/BlockClasses. Only the heap
// class has an observed name, so identify each literal by its storage.
static void checkChain(IntBlock block, Class expected)
{
    Class cls = [block class];
    CHECK(cls == expected);
    Class base = [cls superclass];
    CHECK_STR(class_getName(base), "NSBlock");
    Class root = [base superclass];
    CHECK_STR(class_getName(root), "NSObject");
    CHECK([root superclass] == Nil);
}

int main(void)
{
    Class base = objc_getClass("NSBlock");
    CHECK(base != Nil);
    CHECK(class_getSuperclass(base) == [NSObject class]);
    CHECK(class_getSuperclass([NSObject class]) == Nil);

    // The three kinds and their classes.
    IntBlock global = ^(int x) { return x + 1; };
    CHECK(object_getClass(global) == (Class)_NSConcreteGlobalBlock);
    CHECK(objc_getClass(class_getName((Class)_NSConcreteGlobalBlock)) == (Class)_NSConcreteGlobalBlock);
    CHECK(class_getSuperclass((Class)_NSConcreteGlobalBlock) == base);
    CHECK(objc_getClass(class_getName((Class)_NSConcreteStackBlock)) == (Class)_NSConcreteStackBlock);
    CHECK(class_getSuperclass((Class)_NSConcreteStackBlock) == base);
    CHECK(objc_getClass(class_getName((Class)_NSConcreteMallocBlock)) == (Class)_NSConcreteMallocBlock);
    CHECK(class_getSuperclass((Class)_NSConcreteMallocBlock) == base);
    CHECK_STR(class_getName(object_getClass(global)), class_getName((Class)_NSConcreteGlobalBlock));
    CHECK([global isKindOfClass:[NSObject class]]);
    CHECK([global isKindOfClass:base]);
    CHECK([global respondsToSelector:@selector(copy)]);

    // A block without captures is not copied and not counted.
    CHECK(Block_copy(global) == global);
    CHECK([global copy] == global);
    CHECK([global retain] == global);
    CHECK(objc_retain(global) == global);
    for (int i = 0; i < 10; i++) { [global release]; objc_release(global); Block_release(global); }
    CHECK(global(41) == 42);

    // Foundation/BlockClasses D4 and D6. Inspect the literal before sending copy.
    CHECK(object_getClass(fileScope) == (Class)_NSConcreteGlobalBlock);
    checkChain(fileScope, (Class)_NSConcreteGlobalBlock);
    IntBlock globalCopy = [fileScope copy];
    CHECK(globalCopy == fileScope);
    CHECK(object_getClass(globalCopy) == (Class)_NSConcreteGlobalBlock);
    checkChain(globalCopy, (Class)_NSConcreteGlobalBlock);
    [globalCopy release];

    // A block on the stack; the object it captures is not retained.
    Counted *object = [[Counted alloc] init];
    object->value = 7;
    int factor = 3;
    IntBlock stack = ^(int x) { return x * factor + object->value; };
    CHECK(object_getClass(stack) == (Class)_NSConcreteStackBlock);
    checkChain(stack, (Class)_NSConcreteStackBlock);
    CHECK([object retainCount] == 1);
    CHECK([stack retain] == stack);
    CHECK(objc_retain(stack) == stack);
    [stack release];
    objc_release(stack);
    Block_release(stack);
    CHECK([object retainCount] == 1);
    CHECK(stack(5) == 22);

    // Copy: to the heap once, with the captured object retained once.
    IntBlock heap = Block_copy(stack);
    CHECK(heap != stack);
    CHECK(object_getClass(heap) == (Class)_NSConcreteMallocBlock);
    CHECK_STR(object_getClassName(heap), class_getName((Class)_NSConcreteMallocBlock));
    // Foundation/BlockClasses N3 records the name of the heap class after copying.
    CHECK_STR(object_getClassName(heap), "__NSMallocBlock__");
    CHECK([object retainCount] == 2);
    CHECK(heap(5) == 22);
    factor = 100;
    object->value = 8;
    CHECK(heap(5) == 23);

    // Every way to count a block on the heap is the same count.
    CHECK(Block_copy(heap) == heap);
    CHECK([heap copy] == heap);
    CHECK([heap retain] == heap);
    CHECK(objc_retain(heap) == heap);
    CHECK(objc_retainBlock(heap) == heap);
    CHECK([object retainCount] == 2);
    Block_release(heap);
    [heap release];
    objc_release(heap);
    Block_release(heap);
    [heap release];
    CHECK([object retainCount] == 2);
    CHECK(heap(1) == 11);
    CHECK(atomic_load(&deallocated) == 0);

    // The last release frees the block and releases what it captured.
    [heap release];
    CHECK([object retainCount] == 1);

    // The same through each way of copying and of releasing.
    heap = [stack copy];
    CHECK(heap != stack && [object retainCount] == 2);
    checkChain(heap, (Class)_NSConcreteMallocBlock);
    CHECK_STR(class_getName([heap class]), "__NSMallocBlock__");
    CHECK(object_getClass(stack) == (Class)_NSConcreteStackBlock);
    CHECK(object_getClass(heap) == (Class)_NSConcreteMallocBlock);
    objc_release(heap);
    CHECK([object retainCount] == 1);
    heap = objc_retainBlock(stack);
    CHECK(heap != stack && [object retainCount] == 2);
    Block_release(heap);
    CHECK([object retainCount] == 1);

    // Autorelease: the pool holds the block until it is popped.
    void *pool = objc_autoreleasePoolPush();
    heap = [[stack copy] autorelease];
    CHECK(objc_autorelease(objc_retain(heap)) == heap);
    CHECK([object retainCount] == 2);
    CHECK(heap(0) == 8);
    objc_autoreleasePoolPop(pool);
    CHECK([object retainCount] == 1);

    // Two copies of one stack block are two blocks, each with its own hold on the object.
    IntBlock first = [stack copy], second = [stack copy];
    CHECK(first != second);
    CHECK([object retainCount] == 3);
    [first release];
    CHECK([object retainCount] == 2);
    [second release];
    CHECK([object retainCount] == 1);

    // A block passed to a method is called there, and kept past the frame that made it.
    Keeper *keeper = [[Keeper alloc] init];
    CHECK([keeper call:stack with:2] == 14);
    CHECK([keeper call:global with:2] == 3);
    CHECK([object retainCount] == 1);
    give(keeper, object, 6);
    CHECK([object retainCount] == 2);
    CHECK(overwrite_stack(77) == 154);
    CHECK([keeper fire:4] == 1032);
    give(keeper, object, 9);
    CHECK([object retainCount] == 2);
    CHECK(overwrite_stack(3) == 6);
    CHECK([keeper fire:4] == 1044);
    pool = objc_autoreleasePoolPush();
    IntBlock adder = [keeper adder:30];
    CHECK(object_getClass(adder) == (Class)_NSConcreteMallocBlock);
    CHECK(overwrite_stack(9) == 18);
    CHECK(adder(12) == 42);
    [keeper keep:adder base:0];
    objc_autoreleasePoolPop(pool);
    CHECK([object retainCount] == 1);
    CHECK([keeper fire:1] == 31);
    [keeper release];

    // A variable shared with a block moves to the heap with it and is released with it.
    {
        __block int total = 0;
        __block Counted *shared = [[Counted alloc] init];
        void (^add)(int) = ^(int x) { total += x; shared->value = total; };
        add(1);
        void (^added)(int) = [add copy];
        added(10);
        add(100);
        CHECK(total == 111);
        CHECK(shared->value == 111);
        Counted *was = shared;
        [added release];
        CHECK(total == 111);
        [was release];
    }
    CHECK(atomic_load(&deallocated) == 1);

    // Weak references to a block on the heap.
    heap = [stack copy];
    id weak = nil;
    CHECK(objc_initWeak(&weak, heap) == heap);
    CHECK([object retainCount] == 2);
    id loaded = objc_loadWeakRetained(&weak);
    CHECK(loaded == heap);
    [heap release];
    pool = objc_autoreleasePoolPush();
    CHECK(objc_loadWeak(&weak) == loaded);
    objc_autoreleasePoolPop(pool);
    CHECK([object retainCount] == 2);
    [loaded release];
    CHECK([object retainCount] == 1);
    CHECK(objc_loadWeakRetained(&weak) == nil);
    objc_destroyWeak(&weak);

    // An object associated with a block lives as long as the block.
    static char key;
    heap = [stack copy];
    Counted *attached = [[Counted alloc] init];
    objc_setAssociatedObject(heap, &key, attached, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [attached release];
    CHECK(objc_getAssociatedObject(heap, &key) == attached);
    CHECK(atomic_load(&deallocated) == 1);
    [heap release];
    CHECK(atomic_load(&deallocated) == 2);
    CHECK([object retainCount] == 1);

    // Threads.
    heap = [stack copy];
    pthread_t threads[THREADS];
    for (int i = 0; i < THREADS; i++) pthread_create(&threads[i], NULL, hammer, heap);
    for (int i = 0; i < THREADS; i++) pthread_join(threads[i], NULL);
    CHECK([object retainCount] == 2);
    CHECK(heap(1) == 11);
    [heap release];
    CHECK([object retainCount] == 1);

    // Each captured object once, over many blocks.
    int before = atomic_load(&deallocated);
    for (int i = 0; i < 10000; i++) {
        Counted *one = [[Counted alloc] init];
        one->value = i;
        IntBlock made = [^(int x) { return x + one->value; } copy];
        [one release];
        if (made(1) != i + 1) abort();
        IntBlock again = [made copy];
        [made release];
        objc_release(again);
    }
    CHECK(atomic_load(&deallocated) == before + 10000);

    [object release];
    CHECK(atomic_load(&deallocated) == before + 10001);
    return done("blocks");
}
