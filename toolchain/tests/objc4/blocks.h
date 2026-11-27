// SPDX-License-Identifier: Apache-2.0
// What the tests of blocks use of the Blocks runtime: the two entry points of its Block.h and
// the areas a block's first word names. Declared here so that the tests need only the library.

#ifndef NASHI_OBJC4_BLOCKS_H
#define NASHI_OBJC4_BLOCKS_H

extern void *_Block_copy(const void *block);
extern void _Block_release(const void *block);
extern void *_NSConcreteStackBlock[32];
extern void *_NSConcreteMallocBlock[32];
extern void *_NSConcreteGlobalBlock[32];

#define Block_copy(...) ((__typeof(__VA_ARGS__))_Block_copy((const void *)(__VA_ARGS__)))
#define Block_release(...) _Block_release((const void *)(__VA_ARGS__))

#endif
