// SPDX-License-Identifier: Apache-2.0
// What Freestanding.h declares, with a subclass, a category and a protocol, compiled by clang
// for both architectures of the Nashi target by toolchain/tests/test_objc_metadata.py, which
// reads the object file. It is never linked or run.

#import "Freestanding.h"

@implementation NMBase
+ (instancetype)alloc { return (NMBase *)0; }
- (instancetype)init { return self; }
- (int)value { return 1; }
@end

@interface NMThird : NMBase <NMMarking>
@end
@implementation NMThird
- (int)mark { return [super value]; }
+ (NMBase *)make { return [[NMBase alloc] init]; }
@end

@interface NMBase (More)
- (int)more;
@end
@implementation NMBase (More)
- (int)more { return [self value]; }
@end
