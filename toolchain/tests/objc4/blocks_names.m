// SPDX-License-Identifier: Apache-2.0
// Prints the names of the classes of blocks on the stack, on the heap and global ones, for
// the tests that need a name the runtime has taken.

#include <objc/runtime.h>
#include <stdio.h>
#include "blocks.h"

int main(void)
{
    printf("%s %s %s\n", class_getName((Class)_NSConcreteStackBlock), class_getName((Class)_NSConcreteMallocBlock),
           class_getName((Class)_NSConcreteGlobalBlock));
    return 0;
}
