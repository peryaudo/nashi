// SPDX-License-Identifier: Apache-2.0
// A program with a block and no Blocks runtime in the process (compiled so that the areas it
// names may be absent): the block is called, and where one must be copied the runtime says
// what is missing.

#include <objc/NSObject.h>
#include <objc/objc-abi.h>
#include <stdio.h>

typedef int (^IntBlock)(int);

int main(void)
{
    IntBlock plain = ^(int x) { return x + 1; };
    printf("called: %d\n", plain(1));
    printf("retaining\n");
    fflush(stdout);
    IntBlock kept = objc_retainBlock(plain);
    printf("retained: %d\n", kept(2));
    return 0;
}
