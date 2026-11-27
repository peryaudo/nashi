/*
 * Copyright (c) 2026 the Nashi project.
 *
 * @APPLE_LICENSE_HEADER_START@
 *
 * This file contains Original Code and/or Modifications of Original Code
 * as defined in and that are subject to the Apple Public Source License
 * Version 2.0 (the 'License'). You may not use this file except in
 * compliance with the License. Please obtain a copy of the License at
 * http://www.opensource.apple.com/apsl/ and read it before using this
 * file.
 *
 * The Original Code and all software distributed under the License are
 * distributed on an 'AS IS' basis, WITHOUT WARRANTY OF ANY KIND, EITHER
 * EXPRESS OR IMPLIED, AND APPLE HEREBY DISCLAIMS ALL SUCH WARRANTIES,
 * INCLUDING WITHOUT LIMITATION, ANY WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE, QUIET ENJOYMENT OR NON-INFRINGEMENT.
 * Please see the License for the specific language governing rights and
 * limitations under the License.
 *
 * @APPLE_LICENSE_HEADER_END@
 */

/***********************************************************************
* objc-blocks-elf.mm
* Blocks as objects.
*
* A block's first word names one of the areas a Blocks runtime exports
* (_NSConcreteStackBlock, _NSConcreteMallocBlock, _NSConcreteGlobalBlock),
* which that runtime leaves zeroed for whoever brings Objective-C to make
* classes of. On Darwin a framework above the runtime does that. Nothing
* above this library exists at the time it is needed here (compiled code
* retains and releases blocks through objc_retain and objc_release as soon
* as it runs), so the port does it: it makes the three areas subclasses of
* NSBlock and hands the Blocks runtime the functions that retain, release
* and destruct on its behalf.
*
* The Blocks runtime is not a dependency of this library. It is looked up
* by name when an image registers: among what the whole process sees, and
* then among what the registering image and its dependencies see. A process
* has one; an image that reaches another one is refused.
**********************************************************************/

#include "objc-private.h"
#include "NSObject.h"

// What the Blocks runtime calls for an object a block captured, and for a
// block it is about to free (Block_private.h of the Blocks runtime).
struct Block_callbacks_RR {
    size_t size;
    void (*retain)(const void *);
    void (*release)(const void *);
    void (*destructInstance)(const void *);
};

static struct {
    void *stackArea;
    void *mallocArea;
    void *globalArea;
    void *(*copy)(const void *);
    void (*release)(const void *);
    bool (*tryRetain)(const void *);
    bool (*isDeallocating)(const void *);
    void (*useRR2)(const Block_callbacks_RR *);
} Blocks;

// The areas hold the classes. Their metaclasses are here: a metaclass
// built in place wants as much room as a class does, and an area has room
// for one of the two by that measure.
static void *BlockMetaclasses[3][OBJC_MAX_CLASS_SIZE / sizeof(void *)];

static_assert(sizeof(objc_class) <= OBJC_MAX_CLASS_SIZE,
              "a class does not fit an area of the Blocks runtime");


/***********************************************************************
* NSBlock
* What holds for every block, and how a block that is not on the heap
* answers: retaining and releasing one changes nothing. A block on the
* heap answers with the methods below the class.
**********************************************************************/

OBJC_VISIBLE
@interface NSBlock : NSObject
@end

@implementation NSBlock

- (id)copyWithZone:(struct _NSZone *)zone {
    return (id)Blocks.copy(self);
}

- (id)retain {
    return self;
}

- (oneway void)release {
}

- (BOOL)_tryRetain {
    return YES;
}

- (BOOL)_isDeallocating {
    return NO;
}

@end

static id heapBlockRetain(id self, SEL _cmd)
{
    // Raises the count of a block that is on the heap already.
    Blocks.copy(self);
    return self;
}

static void heapBlockRelease(id self, SEL _cmd)
{
    Blocks.release(self);
}

static BOOL heapBlockTryRetain(id self, SEL _cmd)
{
    return Blocks.tryRetain(self);
}

static BOOL heapBlockIsDeallocating(id self, SEL _cmd)
{
    return Blocks.isDeallocating(self);
}


/***********************************************************************
* What the Blocks runtime calls.
**********************************************************************/

static void retainCapturedObject(const void *object)
{
    objc_retain((id)object);
}

static void releaseCapturedObject(const void *object)
{
    objc_release((id)object);
}

static void destructBlock(const void *block)
{
    // Weak references to the block and its associated objects.
    objc_destructInstance((id)block);
}

static const Block_callbacks_RR Callbacks = {
    sizeof(Block_callbacks_RR),
    retainCapturedObject, releaseCapturedObject, destructBlock,
};


/***********************************************************************
* _objc_elf_blocks_image
* Called for every registered image before its metadata is read, with
* the image's dlopen handle (nullptr for the program and for this
* library). The first time a Blocks runtime is in reach, its areas become
* classes.
**********************************************************************/

static void *lookup(void *handle, const char *name)
{
    void *found = dlsym(RTLD_DEFAULT, name);
    if (!found && handle) found = dlsym(handle, name);
    return found;
}

static const char *objectOf(const void *addr)
{
    Dl_info info;
    if (dladdr(addr, &info) && info.dli_fname) return info.dli_fname;
    return "?";
}

static void *required(void *handle, const char *name, const void *runtime)
{
    void *found = lookup(handle, name);
    if (!found) {
        _objc_fatal("the Blocks runtime of the process (%s) has no %s; the "
                    "runtime needs the BlocksRuntime of the Swift toolchain",
                    objectOf(runtime), name);
    }
    return found;
}

static void makeBlockClass(void *area, void *metaArea, const char *name,
                           bool heap)
{
    for (size_t i = 0; i < OBJC_MAX_CLASS_SIZE; i++) {
        if (((const char *)area)[i] != 0) {
            _objc_fatal("%s of the Blocks runtime (%s) is in use already; "
                        "is a second Objective-C runtime in the process?",
                        name, objectOf(area));
        }
    }

    Class cls = objc_initializeClassPair([NSBlock class], name,
                                         (Class)area, (Class)metaArea);
    if (!cls) {
        _objc_fatal("the class %s for blocks cannot be made: a class of "
                    "that name is registered already", name);
    }
    if (heap) {
        class_addMethod(cls, @selector(retain), (IMP)heapBlockRetain, "@@:");
        class_addMethod(cls, @selector(release), (IMP)heapBlockRelease,
                        "Vv@:");
        class_addMethod(cls, @selector(_tryRetain), (IMP)heapBlockTryRetain,
                        "B@:");
        class_addMethod(cls, @selector(_isDeallocating),
                        (IMP)heapBlockIsDeallocating, "B@:");
    }
    objc_registerClassPair(cls);
}

void _objc_elf_blocks_image(void *handle)
{
    void *stackArea = lookup(handle, "_NSConcreteStackBlock");
    if (!stackArea) return;

    if (Blocks.stackArea) {
        if (stackArea != Blocks.stackArea) {
            _objc_fatal("a second Blocks runtime in the process: %s, after "
                        "%s, whose blocks the runtime has made objects",
                        objectOf(stackArea), objectOf(Blocks.stackArea));
        }
        return;
    }

    Blocks.mallocArea = required(handle, "_NSConcreteMallocBlock", stackArea);
    Blocks.globalArea = required(handle, "_NSConcreteGlobalBlock", stackArea);
    Blocks.copy = (void *(*)(const void *))
        required(handle, "_Block_copy", stackArea);
    Blocks.release = (void (*)(const void *))
        required(handle, "_Block_release", stackArea);
    Blocks.tryRetain = (bool (*)(const void *))
        required(handle, "_Block_tryRetain", stackArea);
    Blocks.isDeallocating = (bool (*)(const void *))
        required(handle, "_Block_isDeallocating", stackArea);
    Blocks.useRR2 = (void (*)(const Block_callbacks_RR *))
        required(handle, "_Block_use_RR2", stackArea);
    Blocks.stackArea = stackArea;

    // Named after the areas, which is what the Blocks runtime calls them.
    makeBlockClass(Blocks.stackArea, BlockMetaclasses[0],
                   "_NSConcreteStackBlock", false);
    makeBlockClass(Blocks.mallocArea, BlockMetaclasses[1],
                   "_NSConcreteMallocBlock", true);
    makeBlockClass(Blocks.globalArea, BlockMetaclasses[2],
                   "_NSConcreteGlobalBlock", false);
    Blocks.useRR2(&Callbacks);
}


/***********************************************************************
* _objc_elf_block_copy
* objc_retainBlock.
**********************************************************************/
void *_objc_elf_block_copy(const void *block)
{
    if (_Block_copy) return _Block_copy(block);
    if (Blocks.copy) return Blocks.copy(block);
    _objc_fatal("objc_retainBlock: the process has no Blocks runtime "
                "(_Block_copy)");
}
