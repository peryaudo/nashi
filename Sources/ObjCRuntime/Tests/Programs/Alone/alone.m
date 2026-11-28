// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Alone, under automatic reference counting.

#import "Helpers.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

@protocol OAAnswering
- (long)answer;
@end

@implementation OAAnswerer
- (long)answer {
    return 42;
}
@end

@implementation OAProxy
- (id)forwardingTargetForSelector:(SEL)aSelector {
    self.asked += 1;
    return self.target;
}
@end

long OASendAnswer(id receiver) {
    return [(id<OAAnswering>)receiver answer];
}

void OAReach(const char *what) {
    NSObject *object = [[NSObject alloc] init];
    fflush(stdout);
    if (strcmp(what, "description") == 0) {
        (void)[object description];
    } else if (strcmp(what, "class-description") == 0) {
        (void)[NSObject description];
    } else if (strcmp(what, "debugDescription") == 0) {
        (void)[object debugDescription];
    } else if (strcmp(what, "class-debugDescription") == 0) {
        (void)[NSObject debugDescription];
    } else if (strcmp(what, "methodSignature") == 0) {
        (void)[object methodSignatureForSelector:@selector(init)];
    } else if (strcmp(what, "instanceMethodSignature") == 0) {
        (void)[NSObject instanceMethodSignatureForSelector:@selector(init)];
    }
    printf("returned from %s\n", what);
    fflush(stdout);
    exit(0);
}
