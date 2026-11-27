// SPDX-License-Identifier: Apache-2.0
// A library of C with blocks, linked against the Blocks runtime and without objcrt.o, for
// blocks_late.m: it brings the Blocks runtime into a process without telling the Objective-C
// runtime, and hands out blocks and the areas their first words name.

#include "blocks.h"

typedef int (^IntBlock)(int);

IntBlock late_global(void)
{
    return ^(int x) { return x + 1; };
}

IntBlock late_heap(int base)
{
    return Block_copy(^(int x) { return x + base; });
}

void late_retain(IntBlock block)
{
    (void)Block_copy(block);
}

void *late_area(int kind)
{
    return kind == 0 ? (void *)_NSConcreteStackBlock : kind == 1 ? (void *)_NSConcreteMallocBlock : (void *)_NSConcreteGlobalBlock;
}
