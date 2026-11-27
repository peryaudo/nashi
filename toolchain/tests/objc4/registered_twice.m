// SPDX-License-Identifier: Apache-2.0
// Linked with two copies of objcrt.o: the image would register twice and every class would
// be read twice. The runtime refuses the second registration and says what is wrong.

#include <objc/NSObject.h>
#include <stdio.h>

@interface Once : NSObject
@end
@implementation Once
@end

int main(void)
{
    printf("main reached\n");
    return 0;
}
