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
* (_NSConcreteStackBlock, _NSConcreteMallocBlock, _NSConcreteGlobalBlock)
* and leaves zeroed for an Objective-C runtime to make classes of. The
* port makes them subclasses of NSBlock and hands the Blocks runtime the
* functions that retain, release and destruct on its behalf.
*
* The Blocks runtime is not a dependency of this library. It is looked up
* by name: when an image registers, among what the whole process sees and
* then among what that image and its dependencies see; and when a block
* whose area is no class yet is sent a message or handed to
* objc_retainBlock, in the object that holds the area. A process has one;
* another one is refused.
**********************************************************************/

#include "objc-private.h"
#include "NSObject.h"

#include <atomic>
#include <pthread.h>

// What the Blocks runtime calls for an object a block captured, and for a
// block it is about to free (Block_private.h of the Blocks runtime).
struct Block_callbacks_RR {
    size_t size;
    void (*retain)(const void *);
    void (*release)(const void *);
    void (*destructInstance)(const void *);
};

struct BlocksRuntime {
    void *stackArea;
    void *mallocArea;
    void *globalArea;
    void *(*copy)(const void *);
    void (*release)(const void *);
    bool (*tryRetain)(const void *);
    bool (*isDeallocating)(const void *);
    void (*useRR2)(const Block_callbacks_RR *);
    // The object that holds stackArea, for messages.
    char object[1024];
};

// The Blocks runtime of the process. Written under BlocksLock; read by
// the methods of blocks, which run once the areas are classes, and
// elsewhere once BlocksAdopted is set.
static BlocksRuntime Blocks;
static std::atomic<bool> BlocksAdopted;

// Held while the areas are made classes. Recursive, so that the thread
// that makes them passes _objc_elf_blocks_settle if it sends a message.
static pthread_mutex_t BlocksLock = PTHREAD_RECURSIVE_MUTEX_INITIALIZER_NP;
std::atomic<bool> _objc_elf_blocks_settling;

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
* The name and the superclass are those test/cacheflush-constant.m of
* objc4 declares.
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
* Finding the Blocks runtime. No lock is held here: the loader takes its
* own for every call, and a registering image holds that one already.
**********************************************************************/

static const char *objectOf(const void *addr)
{
    Dl_info info;
    if (dladdr(addr, &info) && info.dli_fname) return info.dli_fname;
    return "?";
}

// Looks a name up in two scopes in turn. A scope is a dlopen handle,
// RTLD_DEFAULT for what the whole process sees, or nullptr for none.
struct Scopes {
    void *first;
    void *second;

    void *lookup(const char *name) const {
        void *found = dlsym(first, name);
        if (!found && second) found = dlsym(second, name);
        return found;
    }

    void *required(const char *name, const char *object) const {
        void *found = lookup(name);
        if (!found) {
            _objc_fatal("the Blocks runtime of the process (%s) has no %s; "
                        "the runtime needs the BlocksRuntime of the Swift "
                        "toolchain", object, name);
        }
        return found;
    }
};

static bool findBlocksRuntime(const Scopes &scopes, BlocksRuntime &found)
{
    found.stackArea = scopes.lookup("_NSConcreteStackBlock");
    if (!found.stackArea) return false;
    const char *object = found.object;
    snprintf(found.object, sizeof(found.object), "%s",
             objectOf(found.stackArea));

    found.mallocArea = scopes.required("_NSConcreteMallocBlock", object);
    found.globalArea = scopes.required("_NSConcreteGlobalBlock", object);
    found.copy = (void *(*)(const void *))
        scopes.required("_Block_copy", object);
    found.release = (void (*)(const void *))
        scopes.required("_Block_release", object);
    found.tryRetain = (bool (*)(const void *))
        scopes.required("_Block_tryRetain", object);
    found.isDeallocating = (bool (*)(const void *))
        scopes.required("_Block_isDeallocating", object);
    found.useRR2 = (void (*)(const Block_callbacks_RR *))
        scopes.required("_Block_use_RR2", object);
    return true;
}


/***********************************************************************
* Making the areas of a Blocks runtime classes.
**********************************************************************/

// Foundation/BlockClasses n1_chain_nocapture, n2_chain_capture and
// n3_chain_copy_capture record the heap class and its ancestry on Swift
// objects. n9_stack_class_lookup and n9_global_class_lookup record the
// stack and global chains by class lookup. N13 observes the global class on
// Dispatch destructor constants. N14 observes the stack class on a Swift
// completion handler and the heap class on its distinct copy.
// All three inherit directly from NSBlock.
// The storage area symbols follow the Block ABI and libclosure (memo D4 and D6).
static const char * const StackBlockClassName = "__NSStackBlock__";
static const char * const MallocBlockClassName = "__NSMallocBlock__";
static const char * const GlobalBlockClassName = "__NSGlobalBlock__";

static void makeBlockClass(Class base, void *area, const char *areaName,
                           void *metaArea, const char *name, bool heap)
{
    for (size_t i = 0; i < OBJC_MAX_CLASS_SIZE; i++) {
        if (((const char *)area)[i] != 0) {
            _objc_fatal("%s of the Blocks runtime (%s) is in use already; "
                        "is a second Objective-C runtime in the process?",
                        areaName, Blocks.object);
        }
    }

    Class cls = objc_initializeClassPair(base, name,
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

static void adoptBlocksRuntime(const BlocksRuntime &found)
{
    // Initialized before the lock: no message is sent while it is held.
    Class base = [NSBlock class];

    pthread_mutex_lock(&BlocksLock);

    if (Blocks.stackArea) {
        if (found.stackArea != Blocks.stackArea) {
            _objc_fatal("a second Blocks runtime in the process: %s, after "
                        "%s, whose blocks the runtime has made objects",
                        found.object, Blocks.object);
        }
        pthread_mutex_unlock(&BlocksLock);
        return;
    }

    _objc_elf_blocks_settling.store(true);
    Blocks = found;
    makeBlockClass(base, Blocks.stackArea, "_NSConcreteStackBlock",
                   BlockMetaclasses[0], StackBlockClassName, false);
    makeBlockClass(base, Blocks.mallocArea, "_NSConcreteMallocBlock",
                   BlockMetaclasses[1], MallocBlockClassName, true);
    makeBlockClass(base, Blocks.globalArea, "_NSConcreteGlobalBlock",
                   BlockMetaclasses[2], GlobalBlockClassName, false);
    Blocks.useRR2(&Callbacks);
    BlocksAdopted.store(true);
    _objc_elf_blocks_settling.store(false);

    pthread_mutex_unlock(&BlocksLock);
}

static void blocksAtforkPrepare(void) { pthread_mutex_lock(&BlocksLock); }
static void blocksAtforkParent(void) { pthread_mutex_unlock(&BlocksLock); }
static void blocksAtforkChild(void)
{
    // The owner would be a thread of the parent: made anew.
    pthread_mutex_t fresh = PTHREAD_RECURSIVE_MUTEX_INITIALIZER_NP;
    BlocksLock = fresh;
}


/***********************************************************************
* _objc_elf_blocks_init
* Called once, after the runtime's own fork handlers are registered, so
* that BlocksLock is taken before the runtime's locks at a fork as it is
* when the areas are made classes.
**********************************************************************/
void _objc_elf_blocks_init(void)
{
    if (pthread_atfork(blocksAtforkPrepare, blocksAtforkParent,
                       blocksAtforkChild) != 0) {
        _objc_fatal("pthread_atfork failed");
    }
}


/***********************************************************************
* _objc_elf_blocks_image
* Called for every registered image before its metadata is read, with
* the image's dlopen handle (nullptr for the program and for this
* library). The first time a Blocks runtime is in reach, its areas become
* classes.
**********************************************************************/
void _objc_elf_blocks_image(void *handle)
{
    BlocksRuntime found;
    if (findBlocksRuntime(Scopes{RTLD_DEFAULT, handle}, found)) {
        adoptBlocksRuntime(found);
    }
}


/***********************************************************************
* _objc_elf_blocks_settle
* Called before a method is looked up in a class that is all zero, or in
* any class while areas are being made classes. Zeroed memory where a
* class should be is the area of a Blocks runtime that came into the
* process without a registering image (a library without Objective-C,
* loaded after the last one with it): the runtime is looked up in the
* object that holds the area, then in what the whole process sees.
**********************************************************************/

static void settleArea(const void *area)
{
    void *owner = nullptr;
    Dl_info info;
    if (area && dladdr(area, &info) && info.dli_fname) {
        // Null for the program itself, whose names RTLD_DEFAULT sees.
        owner = dlopen(info.dli_fname, RTLD_NOLOAD | RTLD_LAZY);
    }
    BlocksRuntime found;
    Scopes scopes = owner ? Scopes{owner, RTLD_DEFAULT}
                          : Scopes{RTLD_DEFAULT, nullptr};
    if (findBlocksRuntime(scopes, found)) {
        adoptBlocksRuntime(found);
    }
    if (owner) dlclose(owner);
}

void _objc_elf_blocks_settle(const void *cls)
{
    if (((Class)cls)->isaBits() == 0) {
        settleArea(cls);
    } else {
        // Wait for the thread that is making the classes (not itself).
        pthread_mutex_lock(&BlocksLock);
        pthread_mutex_unlock(&BlocksLock);
    }
}


/***********************************************************************
* _objc_elf_block_copy
* objc_retainBlock.
**********************************************************************/
void *_objc_elf_block_copy(const void *block)
{
    // In the process when this library was loaded.
    if (_Block_copy) return _Block_copy(block);

    if (!BlocksAdopted.load()) {
        settleArea(block ? *(const void * const *)block : nullptr);
    }
    if (BlocksAdopted.load()) return Blocks.copy(block);
    _objc_fatal("objc_retainBlock: the process has no Blocks runtime "
                "(_Block_copy)");
}
