// SPDX-License-Identifier: Apache-2.0
// A library with blocks, linked against the Blocks runtime, for blocks_host.c: blocks are
// objects already in its +load, and in what the program calls later.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/objc-abi.h>
#include <objc/objc-internal.h>
#include "blocks.h"
#include "check.h"

static int loaded_result;
static int load_count;

@interface PluginObject : NSObject
@end
@implementation PluginObject
+ (void)load
{
    PluginObject *object = [[PluginObject alloc] init];
    int (^stack)(void) = ^{ return (int)[object retainCount]; };
    int (^heap)(void) = [stack copy];
    loaded_result = heap() * 10;
    [heap release];
    loaded_result += (int)[object retainCount];
    [object release];
    load_count++;
}
@end

int plugin_run(void)
{
    CHECK(load_count == 1);
    CHECK(loaded_result == 21);

    PluginObject *object = [[PluginObject alloc] init];
    int base = 5;
    int (^stack)(int) = ^(int x) { return x + base + (int)[object retainCount]; };
    CHECK(object_getClass(stack) == (Class)_NSConcreteStackBlock);
    CHECK(class_getSuperclass(object_getClass(stack)) == objc_getClass("NSBlock"));
    int (^heap)(int) = objc_retainBlock(stack);
    CHECK(object_getClass(heap) == (Class)_NSConcreteMallocBlock);
    CHECK(heap(1) == 8);
    CHECK(objc_retain(heap) == heap);
    objc_release(heap);
    CHECK([object retainCount] == 2);
    [heap release];
    CHECK([object retainCount] == 1);
    [object release];
    return done("blocks_plugin");
}
