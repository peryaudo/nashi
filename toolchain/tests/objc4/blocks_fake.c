// SPDX-License-Identifier: Apache-2.0
// Stand-ins for a Blocks runtime, for blocks_host.c, each a library of its own that registers
// with the Objective-C runtime (objcrt.o is linked in) and has no Objective-C:
//   FAKE_COMPLETE   everything the Objective-C runtime asks a Blocks runtime for;
//   FAKE_PARTIAL    the area for blocks on the stack and nothing else;
//   FAKE_IN_USE     everything, with an area that is not zero.

#include <stdbool.h>
#include <stddef.h>

#ifdef FAKE_IN_USE
void *_NSConcreteStackBlock[32] = { 0, 0, 0, (void *)1 };
#else
void *_NSConcreteStackBlock[32];
#endif

#ifndef FAKE_PARTIAL
void *_NSConcreteMallocBlock[32];
void *_NSConcreteGlobalBlock[32];
void *_Block_copy(const void *block) { return (void *)block; }
void _Block_release(const void *block) { (void)block; }
bool _Block_tryRetain(const void *block) { (void)block; return true; }
bool _Block_isDeallocating(const void *block) { (void)block; return false; }
void _Block_use_RR2(const void *callbacks) { (void)callbacks; }
#endif
