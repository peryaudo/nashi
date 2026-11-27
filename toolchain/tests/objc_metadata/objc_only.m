// SPDX-License-Identifier: Apache-2.0
// A program of Objective-C alone: swiftc compiles none of its objects, so only the link line
// of swiftc's driver names the runtime's library. toolchain/tests/test_objc_metadata.py has
// the driver link it and runs it.

#import <objc/NSObject.h>
#import <objc/runtime.h>
#import "check.h"

@interface NMAlone : NSObject
- (int)answer;
@end

@implementation NMAlone
- (int)answer { return 9; }
@end

static Class at_start;

// Before main: the image has registered itself by then.
__attribute__((constructor))
static void look_at_start(void)
{
    at_start = objc_getClass("NMAlone");
}

int main(void)
{
    CHECK(at_start != Nil);
    CHECK(at_start == [NMAlone class]);
    NMAlone *alone = [[NMAlone alloc] init];
    CHECK([alone answer] == 9);
    [alone release];
    return done("alone");
}
